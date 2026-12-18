import { describe, expect, it } from "vitest";
import {
  INTERNAL_API_PREFIX,
  INTERNAL_API_ROUTES,
  SERVICE_KEY_SCHEME,
  TENANT_ENV_NAMES,
  TENANT_ENV_SECRET_FILES,
  TENANT_ENV_VALUES,
} from "../src/index.js";

describe("internal API routes", () => {
  it("uses the v1 prefix and the ServiceKey scheme", () => {
    expect(INTERNAL_API_PREFIX).toBe("/internal/v1");
    expect(SERVICE_KEY_SCHEME).toBe("ServiceKey");
  });

  it("lists every agreed route with its method", () => {
    const routes = Object.values(INTERNAL_API_ROUTES).map((r) => `${r.method} ${r.path}`);
    expect(routes).toEqual([
      "GET /status",
      "PUT /limits",
      "POST /bootstrap",
      "POST /initial-sync",
      "POST /go-live",
      "POST /support-sessions/{id}/end",
    ]);
  });
});

describe("tenant environment names", () => {
  it("has no duplicates", () => {
    expect(new Set(TENANT_ENV_NAMES).size).toBe(TENANT_ENV_NAMES.length);
  });

  it("passes every secret as a file path", () => {
    for (const name of TENANT_ENV_SECRET_FILES) expect(name).toMatch(/_FILE$/);
  });

  it("has no secret file names among the plain values", () => {
    for (const name of TENANT_ENV_VALUES) expect(name).not.toMatch(/_FILE$/);
  });
});
