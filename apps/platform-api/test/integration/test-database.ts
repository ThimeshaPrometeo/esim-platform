import { execFile } from "node:child_process";
import { randomBytes } from "node:crypto";
import { existsSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { promisify } from "node:util";
import pg from "pg";

const run = promisify(execFile);
const appDir = fileURLToPath(new URL("../..", import.meta.url));

/** DATABASE_URL from the environment, or from the repo root .env on a developer machine. */
function adminUrl(): string {
  const rootEnv = fileURLToPath(new URL("../../../../.env", import.meta.url));
  if (!process.env.DATABASE_URL && existsSync(rootEnv)) process.loadEnvFile(rootEnv);
  const url = process.env.DATABASE_URL;
  if (!url) throw new Error("DATABASE_URL is not set. Add it to the repo root .env.");
  return url;
}

export interface TestDatabase {
  url: string;
  drop(): Promise<void>;
}

/**
 * Creates an empty database with a random name next to the one in DATABASE_URL,
 * applies every migration to it, and returns its URL. The real database is never touched.
 */
export async function createTestDatabase(): Promise<TestDatabase> {
  const admin = new URL(adminUrl());
  const name = `esim_platform_test_${randomBytes(6).toString("hex")}`;

  const adminClient = new pg.Client({ connectionString: admin.toString() });
  await adminClient.connect();
  await adminClient.query(`CREATE DATABASE "${name}"`);
  await adminClient.end();

  const testUrl = new URL(admin.toString());
  testUrl.pathname = `/${name}`;

  await run("pnpm", ["exec", "prisma", "migrate", "deploy"], {
    cwd: appDir,
    env: { ...process.env, DATABASE_URL: testUrl.toString() },
  });

  return {
    url: testUrl.toString(),
    async drop() {
      const client = new pg.Client({ connectionString: admin.toString() });
      await client.connect();
      await client.query(`DROP DATABASE IF EXISTS "${name}" WITH (FORCE)`);
      await client.end();
    },
  };
}
