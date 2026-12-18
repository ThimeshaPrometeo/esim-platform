import { createServer, type IncomingHttpHeaders, type Server } from "node:http";
import type { AddressInfo } from "node:net";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { GET, POST } from "../app/api/[...path]/route.js";

interface Received {
  method?: string;
  url?: string;
  headers: IncomingHttpHeaders;
  body: string;
}

let api: Server;
let received: Received | undefined;

beforeEach(async () => {
  received = undefined;
  api = createServer((request, response) => {
    let body = "";
    request.on("data", (chunk) => (body += chunk));
    request.on("end", () => {
      received = { method: request.method, url: request.url, headers: request.headers, body };
      response.writeHead(201, {
        "content-type": "application/json",
        "set-cookie": ["a=1; HttpOnly", "b=2; HttpOnly"],
      });
      response.end(JSON.stringify({ done: true }));
    });
  });
  await new Promise<void>((resolve) => api.listen(0, "127.0.0.1", resolve));
  const { port } = api.address() as AddressInfo;
  vi.stubEnv("PLATFORM_API_URL", `http://127.0.0.1:${port}`);
});

afterEach(async () => {
  vi.unstubAllEnvs();
  if (api.listening) {
    api.closeAllConnections();
    await new Promise((resolve) => api.close(resolve));
  }
});

describe("/api proxy", () => {
  it("removes /api and keeps the query", async () => {
    await GET(new Request("http://localhost:3100/api/tenants/api?page=2"));
    expect(received).toMatchObject({ method: "GET", url: "/tenants/api?page=2" });
  });

  it("passes on the method, headers and body, and returns the answer", async () => {
    const response = await POST(
      new Request("http://localhost:3100/api/tenants", {
        method: "POST",
        headers: { "content-type": "application/json", cookie: "session=x" },
        body: JSON.stringify({ name: "Test" }),
      }),
    );
    expect(received).toMatchObject({ method: "POST", url: "/tenants", body: '{"name":"Test"}' });
    expect(received?.headers).toMatchObject({
      "content-type": "application/json",
      cookie: "session=x",
    });
    expect(response.status).toBe(201);
    expect(response.headers.getSetCookie()).toEqual(["a=1; HttpOnly", "b=2; HttpOnly"]);
    expect(await response.json()).toEqual({ done: true });
  });

  it("returns 502 when the API is not running", async () => {
    await new Promise((resolve) => api.close(resolve));
    const response = await GET(new Request("http://localhost:3100/api/health"));
    expect(response.status).toBe(502);
  });
});
