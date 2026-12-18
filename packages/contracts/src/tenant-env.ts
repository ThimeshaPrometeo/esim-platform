/**
 * Names of the environment variables the platform sets on a tenant's containers.
 * Names only: no values are ever written here. The tenant repo must read the same names.
 */

/** Plain values, set directly on the container. */
export const TENANT_ENV_VALUES = ["TENANT_ID", "APP_URL", "SFTP_HOST", "SFTP_USER"] as const;

/**
 * Secrets. Each variable holds the path of a secret file, never the secret itself.
 * The app reads the value from that file at startup.
 * SFTP uses either SFTP_KEY_FILE or SFTP_PASSWORD_FILE, depending on what Yesim provides.
 */
export const TENANT_ENV_SECRET_FILES = [
  "DATABASE_URL_FILE",
  "YESIM_TOKEN_FILE",
  "SFTP_KEY_FILE",
  "SFTP_PASSWORD_FILE",
  "JWT_SIGNING_KEY_FILE",
  "PLATFORM_PUBLIC_KEY_FILE",
  "SERVICE_KEY_HASH_FILE",
] as const;

export const TENANT_ENV_NAMES = [...TENANT_ENV_VALUES, ...TENANT_ENV_SECRET_FILES] as const;

export type TenantEnvValueName = (typeof TENANT_ENV_VALUES)[number];
export type TenantEnvSecretFileName = (typeof TENANT_ENV_SECRET_FILES)[number];
export type TenantEnvName = (typeof TENANT_ENV_NAMES)[number];
