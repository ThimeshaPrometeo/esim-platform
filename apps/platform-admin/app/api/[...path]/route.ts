/**
 * Passes every /api/* request on to platform-api, without the /api part:
 * /api/health here calls /health there. The browser only ever talks to this app.
 */

// These belong to one connection, or are set again by fetch, so they are not passed on.
const SKIPPED_REQUEST_HEADERS = [
  "connection",
  "content-length",
  "expect",
  "host",
  "keep-alive",
  "te",
  "trailer",
  "transfer-encoding",
  "upgrade",
];
// fetch has already unpacked the body, so its original encoding and length no longer apply.
const SKIPPED_RESPONSE_HEADERS = [
  "connection",
  "content-encoding",
  "content-length",
  "keep-alive",
  "transfer-encoding",
];

function copyHeaders(source: Headers, skipped: string[]): Headers {
  const headers = new Headers(source);
  for (const name of skipped) headers.delete(name);
  return headers;
}

async function proxy(request: Request): Promise<Response> {
  const { pathname, search } = new URL(request.url);
  const target = new URL(process.env.PLATFORM_API_URL ?? "http://localhost:5000");
  target.pathname = pathname.replace(/^\/api/, "");
  target.search = search;

  const hasBody = request.method !== "GET" && request.method !== "HEAD";

  let response: Response;
  try {
    response = await fetch(target, {
      method: request.method,
      headers: copyHeaders(request.headers, SKIPPED_REQUEST_HEADERS),
      body: hasBody ? await request.arrayBuffer() : undefined,
      redirect: "manual",
      cache: "no-store",
      signal: request.signal,
    });
  } catch {
    return Response.json({ message: "The platform API is not available." }, { status: 502 });
  }

  return new Response(response.body, {
    status: response.status,
    headers: copyHeaders(response.headers, SKIPPED_RESPONSE_HEADERS),
  });
}

export {
  proxy as DELETE,
  proxy as GET,
  proxy as HEAD,
  proxy as OPTIONS,
  proxy as PATCH,
  proxy as POST,
  proxy as PUT,
};
