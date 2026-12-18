import { PrismaPg } from "@prisma/adapter-pg";
import pg from "pg";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import { PrismaClient } from "../../src/generated/prisma/client.js";
import { createTestDatabase, type TestDatabase } from "./test-database.js";

const PLATFORM_TABLES = [
  "break_glass_session",
  "platform_audit_event",
  "platform_invite",
  "platform_passkey",
  "platform_permission",
  "platform_role",
  "platform_role_permission",
  "platform_session",
  "platform_user",
  "provisioning_job",
  "provisioning_job_step",
  "subscription_invoice",
  "subscription_plan",
  "tenant",
  "tenant_deployment",
  "tenant_limit",
  "tenant_subscription",
  "tenant_usage_snapshot",
  "yesim_connection",
];

let db: TestDatabase;
let client: pg.Client;

beforeAll(async () => {
  db = await createTestDatabase();
  client = new pg.Client({ connectionString: db.url });
  await client.connect();
});

afterAll(async () => {
  await client?.end();
  await db?.drop();
});

/** Runs the statements in a transaction that is always rolled back. */
async function inRollback(fn: () => Promise<void>): Promise<void> {
  await client.query("BEGIN");
  try {
    await fn();
  } finally {
    await client.query("ROLLBACK");
  }
}

async function createOwnerUser(): Promise<string> {
  const { rows } = await client.query<{ id: string }>(
    `INSERT INTO platform_user (username, email, name, role_id)
     SELECT 'test.owner', 'owner@example.com', 'Test Owner', id FROM platform_role WHERE code = 'owner'
     RETURNING id`,
  );
  return rows[0]!.id;
}

describe("platform database built from all migrations", () => {
  it("has exactly the 19 platform tables", async () => {
    const { rows } = await client.query<{ table_name: string }>(
      `SELECT table_name FROM information_schema.tables
       WHERE table_schema = 'public' AND table_type = 'BASE TABLE'
         AND table_name <> '_prisma_migrations'
       ORDER BY table_name`,
    );
    expect(rows.map((r) => r.table_name)).toEqual(PLATFORM_TABLES);
  });

  it("seeds the 4 platform roles", async () => {
    const { rows } = await client.query<{ code: string; name: string }>(
      "SELECT code, name FROM platform_role ORDER BY code",
    );
    expect(rows).toEqual([
      { code: "billing", name: "Billing" },
      { code: "operator", name: "Operator" },
      { code: "owner", name: "Owner" },
      { code: "support", name: "Support" },
    ]);
  });

  it("seeds no permission codes yet", async () => {
    const { rows } = await client.query<{ count: string }>(
      "SELECT count(*) FROM platform_permission",
    );
    expect(rows[0]!.count).toBe("0");
  });

  it("gives new rows a UUID v7 primary key", async () => {
    const { rows } = await client.query<{ version: number }>(
      "SELECT DISTINCT uuid_extract_version(id) AS version FROM platform_role",
    );
    expect(rows).toEqual([{ version: 7 }]);
  });

  it("works with the generated Prisma client", async () => {
    const prisma = new PrismaClient({ adapter: new PrismaPg({ connectionString: db.url }) });
    try {
      const owner = await prisma.platformRole.findUnique({ where: { code: "owner" } });
      expect(owner?.name).toBe("Owner");
    } finally {
      await prisma.$disconnect();
    }
  });
});

describe("platform_audit_event is append-only", () => {
  beforeAll(async () => {
    await client.query(
      "INSERT INTO platform_audit_event (action, hash) VALUES ('test.event', 'h1')",
    );
  });

  it("accepts new rows", async () => {
    const { rows } = await client.query<{ count: string }>(
      "SELECT count(*) FROM platform_audit_event",
    );
    expect(rows[0]!.count).toBe("1");
  });

  it("rejects UPDATE", async () => {
    await expect(
      client.query("UPDATE platform_audit_event SET action = 'changed'"),
    ).rejects.toThrow(/append-only: UPDATE is not allowed/);
  });

  it("rejects DELETE", async () => {
    await expect(client.query("DELETE FROM platform_audit_event")).rejects.toThrow(
      /append-only: DELETE is not allowed/,
    );
  });

  it("rejects TRUNCATE", async () => {
    await expect(client.query("TRUNCATE platform_audit_event")).rejects.toThrow(
      /append-only: TRUNCATE is not allowed/,
    );
  });
});

describe("rules enforced by the database", () => {
  it("accepts a valid tenant slug and rejects a bad one", async () => {
    await inRollback(async () => {
      const ownerId = await createOwnerUser();
      const insert = (slug: string) =>
        client.query(
          `INSERT INTO tenant (name, slug, owner_name, owner_email, created_by)
           VALUES ('Test', $1, 'Owner', 'owner@example.com', $2)`,
          [slug, ownerId],
        );
      await insert("enigma");
      await client.query("SAVEPOINT bad_slug");
      await expect(insert("Bad-Slug")).rejects.toThrow(/tenant_slug_format_check/);
      await client.query("ROLLBACK TO SAVEPOINT bad_slug");
    });
  });

  it("treats staff emails as unique regardless of capitals", async () => {
    await inRollback(async () => {
      await createOwnerUser();
      await expect(
        client.query(
          `INSERT INTO platform_user (username, email, name, role_id)
           SELECT 'other', 'OWNER@example.com', 'Other', id FROM platform_role WHERE code = 'owner'`,
        ),
      ).rejects.toThrow(/platform_user_email_key/);
    });
  });

  it("allows only one current subscription per tenant", async () => {
    await inRollback(async () => {
      const ownerId = await createOwnerUser();
      await client.query(
        `INSERT INTO tenant (name, slug, owner_name, owner_email, created_by)
         VALUES ('Test', 'enigma', 'Owner', 'owner@example.com', $1)`,
        [ownerId],
      );
      await client.query(
        `INSERT INTO subscription_plan (code, name, price, billing_interval, isolation_tier)
         VALUES ('TEST', 'Test', 0, 'monthly', 'dedicated_database')`,
      );
      const subscribe = (status: string) =>
        client.query(
          `INSERT INTO tenant_subscription (tenant_id, plan_id, status, starts_at, created_by)
           SELECT t.id, p.id, $1::subscription_status, now(), $2
           FROM tenant t, subscription_plan p`,
          [status, ownerId],
        );
      await subscribe("active");
      await subscribe("ended");
      await expect(subscribe("trial")).rejects.toThrow(/tenant_subscription_one_current_key/);
    });
  });
});
