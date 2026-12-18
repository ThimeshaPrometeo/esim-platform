/**
 * Calls the platform makes to one tenant's internal API.
 * Every route is under INTERNAL_API_PREFIX and is called with that tenant's own
 * service key, sent as "Authorization: ServiceKey <key>".
 *
 * The request and response shapes are still empty. They must match the
 * contract agreed with the tenant repo.
 */

export const INTERNAL_API_PREFIX = "/internal/v1";

/** Scheme used in the Authorization header: "Authorization: ServiceKey <key>". */
export const SERVICE_KEY_SCHEME = "ServiceKey";

export const INTERNAL_API_ROUTES = {
  status: { method: "GET", path: "/status" },
  limits: { method: "PUT", path: "/limits" },
  bootstrap: { method: "POST", path: "/bootstrap" },
  initialSync: { method: "POST", path: "/initial-sync" },
  goLive: { method: "POST", path: "/go-live" },
  supportSessionEnd: { method: "POST", path: "/support-sessions/{id}/end" },
} as const;

export type InternalApiRouteName = keyof typeof INTERNAL_API_ROUTES;

type Empty = Record<string, never>;

// GET /internal/v1/status
// TODO: app version, schema version, sync progress, eSIM count, first webhook time, first CDR time.
export type TenantStatusResponse = Empty;

// PUT /internal/v1/limits (also used to suspend or resume the tenant)
// TODO: the tenant's limits, enabled features and suspended flag.
export type TenantLimitsRequest = Empty;
// TODO: confirm what the tenant returns.
export type TenantLimitsResponse = Empty;

// POST /internal/v1/bootstrap (seeds data only, starts no jobs)
// TODO: tenant settings, limits, reseller organisation, default brand, first admin.
export type TenantBootstrapRequest = Empty;
// TODO: confirm what the tenant returns.
export type TenantBootstrapResponse = Empty;

// POST /internal/v1/initial-sync (first tariff and account sync, run as jobs)
// TODO: confirm whether any input is needed.
export type TenantInitialSyncRequest = Empty;
// TODO: confirm what the tenant returns; progress is read through status.
export type TenantInitialSyncResponse = Empty;

// POST /internal/v1/go-live (recurring jobs start here)
// TODO: confirm whether any input is needed.
export type TenantGoLiveRequest = Empty;
// TODO: confirm what the tenant returns.
export type TenantGoLiveResponse = Empty;

// POST /internal/v1/support-sessions/{id}/end
// TODO: confirm whether any input is needed besides the session id in the path.
export type TenantSupportSessionEndRequest = Empty;
// TODO: confirm what the tenant returns.
export type TenantSupportSessionEndResponse = Empty;
