import type { INestApplication } from "@nestjs/common";
import { Test } from "@nestjs/testing";
import { afterEach, describe, expect, it, vi } from "vitest";
import { ApiModule } from "../src/api.module.js";
import { setupSwagger } from "../src/swagger.js";

let app: INestApplication | undefined;

async function start(swaggerEnabled: string): Promise<string> {
  vi.stubEnv("SWAGGER_ENABLED", swaggerEnabled);
  const module = await Test.createTestingModule({ imports: [ApiModule] }).compile();
  app = module.createNestApplication({ logger: false });
  setupSwagger(app);
  await app.listen(0, "127.0.0.1");
  return app.getUrl();
}

afterEach(async () => {
  await app?.close();
  app = undefined;
  vi.unstubAllEnvs();
});

describe("platform-api", () => {
  it("answers GET /health", async () => {
    const response = await fetch(`${await start("false")}/health`);
    expect(response.status).toBe(200);
    expect(await response.json()).toEqual({ status: "ok" });
  });

  it("documents /health when Swagger is on", async () => {
    const url = await start("true");
    expect((await fetch(`${url}/docs`)).status).toBe(200);
    const spec = (await (await fetch(`${url}/docs-json`)).json()) as {
      paths: Record<string, unknown>;
    };
    expect(spec.paths).toHaveProperty("/health");
  });

  it("hides the documentation when Swagger is off", async () => {
    const url = await start("false");
    expect((await fetch(`${url}/docs`)).status).toBe(404);
    expect((await fetch(`${url}/docs-json`)).status).toBe(404);
  });
});
