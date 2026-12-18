-- Platform database: initial schema (19 tables).
-- Generated from prisma/schema.prisma, plus the hand-written parts marked "Hand-written".

-- Hand-written: case-insensitive text, used for usernames and emails.
CREATE EXTENSION IF NOT EXISTS citext;

-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateEnum
CREATE TYPE "billing_interval" AS ENUM ('monthly', 'yearly');

-- CreateEnum
CREATE TYPE "isolation_tier" AS ENUM ('dedicated_server', 'dedicated_database');

-- CreateEnum
CREATE TYPE "plan_status" AS ENUM ('active', 'retired');

-- CreateEnum
CREATE TYPE "tenant_status" AS ENUM ('provisioning', 'trial', 'active', 'suspended', 'cancelled', 'deleted');

-- CreateEnum
CREATE TYPE "subscription_status" AS ENUM ('trial', 'active', 'past_due', 'cancelled', 'ended');

-- CreateEnum
CREATE TYPE "invoice_status" AS ENUM ('draft', 'issued', 'paid', 'overdue', 'void');

-- CreateEnum
CREATE TYPE "deployment_status" AS ENUM ('provisioning', 'ready', 'failed', 'suspended', 'decommissioned');

-- CreateEnum
CREATE TYPE "cdr_source" AS ENUM ('sftp');

-- CreateEnum
CREATE TYPE "yesim_connection_status" AS ENUM ('active', 'invalid', 'disabled');

-- CreateEnum
CREATE TYPE "provisioning_job_type" AS ENUM ('create', 'migrate_schema', 'change_plan', 'suspend', 'resume', 'backup', 'export', 'delete', 'upgrade');

-- CreateEnum
CREATE TYPE "provisioning_job_status" AS ENUM ('queued', 'running', 'waiting_manual', 'succeeded', 'failed', 'cancelled');

-- CreateEnum
CREATE TYPE "provisioning_step_status" AS ENUM ('pending', 'running', 'done', 'failed', 'waiting_manual', 'skipped');

-- CreateEnum
CREATE TYPE "platform_user_status" AS ENUM ('invited', 'active', 'locked', 'disabled');

-- CreateTable
CREATE TABLE "subscription_plan" (
    "id" UUID NOT NULL DEFAULT uuidv7(),
    "code" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "description" TEXT,
    "price" DECIMAL(18,6) NOT NULL,
    "currency" CHAR(3) NOT NULL DEFAULT 'EUR',
    "billing_interval" "billing_interval" NOT NULL,
    "isolation_tier" "isolation_tier" NOT NULL,
    "trial_days" INTEGER,
    "max_sub_resellers" INTEGER,
    "max_esims" INTEGER,
    "max_users" INTEGER,
    "max_package_templates" INTEGER,
    "max_storage_gb" INTEGER,
    "custom_branding" BOOLEAN NOT NULL DEFAULT false,
    "custom_domain" BOOLEAN NOT NULL DEFAULT false,
    "api_access" BOOLEAN NOT NULL DEFAULT false,
    "status" "plan_status" NOT NULL DEFAULT 'active',
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "subscription_plan_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "tenant" (
    "id" UUID NOT NULL DEFAULT uuidv7(),
    "name" TEXT NOT NULL,
    "slug" TEXT NOT NULL,
    "status" "tenant_status" NOT NULL DEFAULT 'provisioning',
    "owner_name" TEXT NOT NULL,
    "owner_email" CITEXT NOT NULL,
    "billing_email" CITEXT,
    "country" CHAR(2),
    "notes" TEXT,
    "created_by" UUID NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "deleted_at" TIMESTAMPTZ(6),

    CONSTRAINT "tenant_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "tenant_limit" (
    "tenant_id" UUID NOT NULL,
    "max_sub_resellers" INTEGER,
    "max_esims" INTEGER,
    "max_users" INTEGER,
    "max_package_templates" INTEGER,
    "max_storage_gb" INTEGER,
    "custom_branding" BOOLEAN NOT NULL DEFAULT false,
    "custom_domain" BOOLEAN NOT NULL DEFAULT false,
    "api_access" BOOLEAN NOT NULL DEFAULT false,
    "is_custom" BOOLEAN NOT NULL DEFAULT false,
    "updated_by" UUID,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "tenant_limit_pkey" PRIMARY KEY ("tenant_id")
);

-- CreateTable
CREATE TABLE "tenant_subscription" (
    "id" UUID NOT NULL DEFAULT uuidv7(),
    "tenant_id" UUID NOT NULL,
    "plan_id" UUID NOT NULL,
    "status" "subscription_status" NOT NULL,
    "price_override" DECIMAL(18,6),
    "starts_at" TIMESTAMPTZ(6) NOT NULL,
    "ends_at" TIMESTAMPTZ(6),
    "renews_at" TIMESTAMPTZ(6),
    "cancelled_at" TIMESTAMPTZ(6),
    "created_by" UUID NOT NULL,

    CONSTRAINT "tenant_subscription_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "subscription_invoice" (
    "id" UUID NOT NULL DEFAULT uuidv7(),
    "invoice_number" TEXT NOT NULL,
    "tenant_subscription_id" UUID NOT NULL,
    "period_start" TIMESTAMPTZ(6) NOT NULL,
    "period_end" TIMESTAMPTZ(6) NOT NULL,
    "amount" DECIMAL(18,6) NOT NULL,
    "currency" CHAR(3) NOT NULL DEFAULT 'EUR',
    "status" "invoice_status" NOT NULL DEFAULT 'draft',
    "issued_at" TIMESTAMPTZ(6),
    "due_at" TIMESTAMPTZ(6),
    "paid_at" TIMESTAMPTZ(6),
    "payment_reference" TEXT,

    CONSTRAINT "subscription_invoice_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "tenant_deployment" (
    "tenant_id" UUID NOT NULL,
    "server_host" TEXT,
    "region" TEXT,
    "db_host" TEXT,
    "db_name" TEXT,
    "db_secret_ref" TEXT,
    "app_domain" TEXT,
    "tenant_image_version" TEXT,
    "service_key_secret_ref" TEXT,
    "schema_version" TEXT,
    "last_migrated_at" TIMESTAMPTZ(6),
    "status" "deployment_status" NOT NULL DEFAULT 'provisioning',
    "provisioned_at" TIMESTAMPTZ(6),
    "decommissioned_at" TIMESTAMPTZ(6),

    CONSTRAINT "tenant_deployment_pkey" PRIMARY KEY ("tenant_id")
);

-- CreateTable
CREATE TABLE "yesim_connection" (
    "tenant_id" UUID NOT NULL,
    "api_base_url" TEXT NOT NULL,
    "token_secret_ref" TEXT NOT NULL,
    "yesim_reseller_id" TEXT,
    "network_profile_id" TEXT,
    "default_pool_account_id" TEXT,
    "cdr_source" "cdr_source" NOT NULL DEFAULT 'sftp',
    "cdr_host" TEXT,
    "cdr_folder" TEXT,
    "cdr_interval_minutes" INTEGER NOT NULL DEFAULT 15,
    "allowlisted_ip" INET,
    "cdr_secret_ref" TEXT,
    "sftp_username" TEXT,
    "last_cdr_file_at" TIMESTAMPTZ(6),
    "status" "yesim_connection_status" NOT NULL DEFAULT 'active',
    "last_verified_at" TIMESTAMPTZ(6),
    "webhooks_verified_at" TIMESTAMPTZ(6),
    "first_cdr_at" TIMESTAMPTZ(6),

    CONSTRAINT "yesim_connection_pkey" PRIMARY KEY ("tenant_id")
);

-- CreateTable
CREATE TABLE "provisioning_job" (
    "id" UUID NOT NULL DEFAULT uuidv7(),
    "tenant_id" UUID NOT NULL,
    "type" "provisioning_job_type" NOT NULL,
    "status" "provisioning_job_status" NOT NULL DEFAULT 'queued',
    "current_step" TEXT,
    "requested_by" UUID NOT NULL,
    "started_at" TIMESTAMPTZ(6),
    "finished_at" TIMESTAMPTZ(6),
    "log" TEXT,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "provisioning_job_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "provisioning_job_step" (
    "id" UUID NOT NULL DEFAULT uuidv7(),
    "provisioning_job_id" UUID NOT NULL,
    "step_key" TEXT NOT NULL,
    "position" INTEGER NOT NULL,
    "status" "provisioning_step_status" NOT NULL DEFAULT 'pending',
    "attempts" INTEGER NOT NULL DEFAULT 0,
    "started_at" TIMESTAMPTZ(6),
    "finished_at" TIMESTAMPTZ(6),
    "error" TEXT,
    "output" JSONB,

    CONSTRAINT "provisioning_job_step_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "tenant_usage_snapshot" (
    "id" UUID NOT NULL DEFAULT uuidv7(),
    "tenant_id" UUID NOT NULL,
    "taken_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "sub_reseller_count" INTEGER NOT NULL,
    "agent_count" INTEGER NOT NULL,
    "esim_count" INTEGER NOT NULL,
    "user_count" INTEGER NOT NULL,
    "storage_gb" DECIMAL(12,3) NOT NULL,

    CONSTRAINT "tenant_usage_snapshot_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "platform_user" (
    "id" UUID NOT NULL DEFAULT uuidv7(),
    "username" CITEXT NOT NULL,
    "email" CITEXT NOT NULL,
    "password_hash" TEXT,
    "name" TEXT NOT NULL,
    "totp_secret_enc" TEXT,
    "role_id" UUID NOT NULL,
    "status" "platform_user_status" NOT NULL DEFAULT 'invited',
    "failed_login_count" INTEGER NOT NULL DEFAULT 0,
    "locked_until" TIMESTAMPTZ(6),
    "last_login_at" TIMESTAMPTZ(6),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "platform_user_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "platform_role" (
    "id" UUID NOT NULL DEFAULT uuidv7(),
    "code" TEXT NOT NULL,
    "name" TEXT NOT NULL,

    CONSTRAINT "platform_role_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "platform_permission" (
    "id" UUID NOT NULL DEFAULT uuidv7(),
    "code" TEXT NOT NULL,
    "description" TEXT NOT NULL,
    "requires_mfa" BOOLEAN NOT NULL DEFAULT false,

    CONSTRAINT "platform_permission_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "platform_role_permission" (
    "role_id" UUID NOT NULL,
    "permission_id" UUID NOT NULL,

    CONSTRAINT "platform_role_permission_pkey" PRIMARY KEY ("role_id","permission_id")
);

-- CreateTable
CREATE TABLE "platform_passkey" (
    "id" UUID NOT NULL DEFAULT uuidv7(),
    "platform_user_id" UUID NOT NULL,
    "credential_id" TEXT NOT NULL,
    "public_key" BYTEA NOT NULL,
    "sign_count" BIGINT NOT NULL DEFAULT 0,
    "name" TEXT NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "last_used_at" TIMESTAMPTZ(6),

    CONSTRAINT "platform_passkey_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "platform_session" (
    "id" UUID NOT NULL DEFAULT uuidv7(),
    "platform_user_id" UUID NOT NULL,
    "refresh_token_hash" TEXT NOT NULL,
    "ip" INET,
    "user_agent" TEXT,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "last_used_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expires_at" TIMESTAMPTZ(6) NOT NULL,
    "revoked_at" TIMESTAMPTZ(6),

    CONSTRAINT "platform_session_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "platform_invite" (
    "id" UUID NOT NULL DEFAULT uuidv7(),
    "email" CITEXT NOT NULL,
    "role_id" UUID NOT NULL,
    "token_hash" TEXT NOT NULL,
    "invited_by" UUID NOT NULL,
    "expires_at" TIMESTAMPTZ(6) NOT NULL,
    "accepted_at" TIMESTAMPTZ(6),
    "revoked_at" TIMESTAMPTZ(6),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "platform_invite_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "break_glass_session" (
    "id" UUID NOT NULL DEFAULT uuidv7(),
    "tenant_id" UUID NOT NULL,
    "org_id" UUID,
    "platform_user_id" UUID NOT NULL,
    "ticket_ref" TEXT NOT NULL,
    "reason" TEXT NOT NULL,
    "starts_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expires_at" TIMESTAMPTZ(6) NOT NULL,
    "ended_at" TIMESTAMPTZ(6),

    CONSTRAINT "break_glass_session_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "platform_audit_event" (
    "id" UUID NOT NULL DEFAULT uuidv7(),
    "platform_user_id" UUID,
    "tenant_id" UUID,
    "action" TEXT NOT NULL,
    "details" JSONB,
    "request_id" TEXT,
    "prev_hash" TEXT,
    "hash" TEXT NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "platform_audit_event_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "subscription_plan_code_key" ON "subscription_plan"("code");

-- CreateIndex
CREATE UNIQUE INDEX "tenant_slug_key" ON "tenant"("slug");

-- CreateIndex
CREATE INDEX "tenant_created_by_idx" ON "tenant"("created_by");

-- CreateIndex
CREATE INDEX "tenant_limit_updated_by_idx" ON "tenant_limit"("updated_by");

-- CreateIndex
CREATE INDEX "tenant_subscription_tenant_id_idx" ON "tenant_subscription"("tenant_id");

-- CreateIndex
CREATE INDEX "tenant_subscription_plan_id_idx" ON "tenant_subscription"("plan_id");

-- CreateIndex
CREATE INDEX "tenant_subscription_created_by_idx" ON "tenant_subscription"("created_by");

-- CreateIndex
CREATE UNIQUE INDEX "tenant_subscription_one_current_key" ON "tenant_subscription"("tenant_id") WHERE (status = ANY (ARRAY['trial'::subscription_status, 'active'::subscription_status, 'past_due'::subscription_status]));

-- CreateIndex
CREATE UNIQUE INDEX "subscription_invoice_invoice_number_key" ON "subscription_invoice"("invoice_number");

-- CreateIndex
CREATE INDEX "subscription_invoice_tenant_subscription_id_idx" ON "subscription_invoice"("tenant_subscription_id");

-- CreateIndex
CREATE UNIQUE INDEX "tenant_deployment_db_name_key" ON "tenant_deployment"("db_name");

-- CreateIndex
CREATE UNIQUE INDEX "tenant_deployment_app_domain_key" ON "tenant_deployment"("app_domain");

-- CreateIndex
CREATE UNIQUE INDEX "yesim_connection_yesim_reseller_id_key" ON "yesim_connection"("yesim_reseller_id");

-- CreateIndex
CREATE INDEX "provisioning_job_tenant_id_status_idx" ON "provisioning_job"("tenant_id", "status");

-- CreateIndex
CREATE INDEX "provisioning_job_requested_by_idx" ON "provisioning_job"("requested_by");

-- CreateIndex
CREATE UNIQUE INDEX "provisioning_job_step_provisioning_job_id_position_key" ON "provisioning_job_step"("provisioning_job_id", "position");

-- CreateIndex
CREATE UNIQUE INDEX "provisioning_job_step_provisioning_job_id_step_key_key" ON "provisioning_job_step"("provisioning_job_id", "step_key");

-- CreateIndex
CREATE INDEX "tenant_usage_snapshot_tenant_id_taken_at_idx" ON "tenant_usage_snapshot"("tenant_id", "taken_at");

-- CreateIndex
CREATE UNIQUE INDEX "platform_user_username_key" ON "platform_user"("username");

-- CreateIndex
CREATE UNIQUE INDEX "platform_user_email_key" ON "platform_user"("email");

-- CreateIndex
CREATE INDEX "platform_user_role_id_idx" ON "platform_user"("role_id");

-- CreateIndex
CREATE UNIQUE INDEX "platform_role_code_key" ON "platform_role"("code");

-- CreateIndex
CREATE UNIQUE INDEX "platform_permission_code_key" ON "platform_permission"("code");

-- CreateIndex
CREATE INDEX "platform_role_permission_permission_id_idx" ON "platform_role_permission"("permission_id");

-- CreateIndex
CREATE UNIQUE INDEX "platform_passkey_credential_id_key" ON "platform_passkey"("credential_id");

-- CreateIndex
CREATE INDEX "platform_passkey_platform_user_id_idx" ON "platform_passkey"("platform_user_id");

-- CreateIndex
CREATE UNIQUE INDEX "platform_session_refresh_token_hash_key" ON "platform_session"("refresh_token_hash");

-- CreateIndex
CREATE INDEX "platform_session_platform_user_id_idx" ON "platform_session"("platform_user_id");

-- CreateIndex
CREATE UNIQUE INDEX "platform_invite_token_hash_key" ON "platform_invite"("token_hash");

-- CreateIndex
CREATE INDEX "platform_invite_role_id_idx" ON "platform_invite"("role_id");

-- CreateIndex
CREATE INDEX "platform_invite_invited_by_idx" ON "platform_invite"("invited_by");

-- CreateIndex
CREATE INDEX "platform_invite_email_idx" ON "platform_invite"("email");

-- CreateIndex
CREATE INDEX "break_glass_session_tenant_id_idx" ON "break_glass_session"("tenant_id");

-- CreateIndex
CREATE INDEX "break_glass_session_platform_user_id_idx" ON "break_glass_session"("platform_user_id");

-- CreateIndex
CREATE INDEX "platform_audit_event_platform_user_id_idx" ON "platform_audit_event"("platform_user_id");

-- CreateIndex
CREATE INDEX "platform_audit_event_tenant_id_created_at_idx" ON "platform_audit_event"("tenant_id", "created_at");

-- CreateIndex
CREATE INDEX "platform_audit_event_created_at_idx" ON "platform_audit_event"("created_at");

-- AddForeignKey
ALTER TABLE "tenant" ADD CONSTRAINT "tenant_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "platform_user"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "tenant_limit" ADD CONSTRAINT "tenant_limit_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "tenant_limit" ADD CONSTRAINT "tenant_limit_updated_by_fkey" FOREIGN KEY ("updated_by") REFERENCES "platform_user"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "tenant_subscription" ADD CONSTRAINT "tenant_subscription_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenant"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "tenant_subscription" ADD CONSTRAINT "tenant_subscription_plan_id_fkey" FOREIGN KEY ("plan_id") REFERENCES "subscription_plan"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "tenant_subscription" ADD CONSTRAINT "tenant_subscription_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "platform_user"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "subscription_invoice" ADD CONSTRAINT "subscription_invoice_tenant_subscription_id_fkey" FOREIGN KEY ("tenant_subscription_id") REFERENCES "tenant_subscription"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "tenant_deployment" ADD CONSTRAINT "tenant_deployment_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "yesim_connection" ADD CONSTRAINT "yesim_connection_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "provisioning_job" ADD CONSTRAINT "provisioning_job_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenant"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "provisioning_job" ADD CONSTRAINT "provisioning_job_requested_by_fkey" FOREIGN KEY ("requested_by") REFERENCES "platform_user"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "provisioning_job_step" ADD CONSTRAINT "provisioning_job_step_provisioning_job_id_fkey" FOREIGN KEY ("provisioning_job_id") REFERENCES "provisioning_job"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "tenant_usage_snapshot" ADD CONSTRAINT "tenant_usage_snapshot_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenant"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "platform_user" ADD CONSTRAINT "platform_user_role_id_fkey" FOREIGN KEY ("role_id") REFERENCES "platform_role"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "platform_role_permission" ADD CONSTRAINT "platform_role_permission_role_id_fkey" FOREIGN KEY ("role_id") REFERENCES "platform_role"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "platform_role_permission" ADD CONSTRAINT "platform_role_permission_permission_id_fkey" FOREIGN KEY ("permission_id") REFERENCES "platform_permission"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "platform_passkey" ADD CONSTRAINT "platform_passkey_platform_user_id_fkey" FOREIGN KEY ("platform_user_id") REFERENCES "platform_user"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "platform_session" ADD CONSTRAINT "platform_session_platform_user_id_fkey" FOREIGN KEY ("platform_user_id") REFERENCES "platform_user"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "platform_invite" ADD CONSTRAINT "platform_invite_role_id_fkey" FOREIGN KEY ("role_id") REFERENCES "platform_role"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "platform_invite" ADD CONSTRAINT "platform_invite_invited_by_fkey" FOREIGN KEY ("invited_by") REFERENCES "platform_user"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "break_glass_session" ADD CONSTRAINT "break_glass_session_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenant"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "break_glass_session" ADD CONSTRAINT "break_glass_session_platform_user_id_fkey" FOREIGN KEY ("platform_user_id") REFERENCES "platform_user"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "platform_audit_event" ADD CONSTRAINT "platform_audit_event_platform_user_id_fkey" FOREIGN KEY ("platform_user_id") REFERENCES "platform_user"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "platform_audit_event" ADD CONSTRAINT "platform_audit_event_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenant"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- ---------------------------------------------------------------------------
-- Hand-written: check constraints
-- ---------------------------------------------------------------------------

-- 3 to 32 lowercase letters and digits, starting with a letter. The slug is used in
-- the tenant's hostname and database name, which allow different characters.
ALTER TABLE "tenant" ADD CONSTRAINT "tenant_slug_format_check"
  CHECK (slug ~ '^[a-z][a-z0-9]{2,31}$');
ALTER TABLE "tenant" ADD CONSTRAINT "tenant_country_format_check"
  CHECK (country IS NULL OR country ~ '^[A-Z]{2}$');

-- EUR only.
ALTER TABLE "subscription_plan" ADD CONSTRAINT "subscription_plan_currency_check"
  CHECK (currency = 'EUR');
ALTER TABLE "subscription_invoice" ADD CONSTRAINT "subscription_invoice_currency_check"
  CHECK (currency = 'EUR');

-- No negative money or counts.
ALTER TABLE "subscription_plan" ADD CONSTRAINT "subscription_plan_amounts_check"
  CHECK (price >= 0 AND (trial_days IS NULL OR trial_days >= 0)
    AND (max_sub_resellers IS NULL OR max_sub_resellers >= 0)
    AND (max_esims IS NULL OR max_esims >= 0)
    AND (max_users IS NULL OR max_users >= 0)
    AND (max_package_templates IS NULL OR max_package_templates >= 0)
    AND (max_storage_gb IS NULL OR max_storage_gb >= 0));
ALTER TABLE "tenant_limit" ADD CONSTRAINT "tenant_limit_amounts_check"
  CHECK ((max_sub_resellers IS NULL OR max_sub_resellers >= 0)
    AND (max_esims IS NULL OR max_esims >= 0)
    AND (max_users IS NULL OR max_users >= 0)
    AND (max_package_templates IS NULL OR max_package_templates >= 0)
    AND (max_storage_gb IS NULL OR max_storage_gb >= 0));
ALTER TABLE "tenant_subscription" ADD CONSTRAINT "tenant_subscription_price_override_check"
  CHECK (price_override IS NULL OR price_override >= 0);
ALTER TABLE "subscription_invoice" ADD CONSTRAINT "subscription_invoice_amount_check"
  CHECK (amount >= 0);
ALTER TABLE "subscription_invoice" ADD CONSTRAINT "subscription_invoice_period_check"
  CHECK (period_end > period_start);
ALTER TABLE "tenant_usage_snapshot" ADD CONSTRAINT "tenant_usage_snapshot_counts_check"
  CHECK (sub_reseller_count >= 0 AND agent_count >= 0 AND esim_count >= 0
    AND user_count >= 0 AND storage_gb >= 0);
ALTER TABLE "platform_user" ADD CONSTRAINT "platform_user_failed_login_count_check"
  CHECK (failed_login_count >= 0);
ALTER TABLE "platform_passkey" ADD CONSTRAINT "platform_passkey_sign_count_check"
  CHECK (sign_count >= 0);
ALTER TABLE "provisioning_job_step" ADD CONSTRAINT "provisioning_job_step_numbers_check"
  CHECK (position >= 1 AND attempts >= 0);

-- Yesim allows CDR files every 5, 10, 15, 20, 30 or 60 minutes.
ALTER TABLE "yesim_connection" ADD CONSTRAINT "yesim_connection_cdr_interval_check"
  CHECK (cdr_interval_minutes IN (5, 10, 15, 20, 30, 60));

-- A session or invite must end after it starts.
ALTER TABLE "break_glass_session" ADD CONSTRAINT "break_glass_session_period_check"
  CHECK (expires_at > starts_at);
ALTER TABLE "platform_session" ADD CONSTRAINT "platform_session_period_check"
  CHECK (expires_at > created_at);
ALTER TABLE "platform_invite" ADD CONSTRAINT "platform_invite_period_check"
  CHECK (expires_at > created_at);

-- ---------------------------------------------------------------------------
-- Hand-written: platform_audit_event is append-only
-- ---------------------------------------------------------------------------

CREATE FUNCTION "platform_audit_event_reject_change"() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  RAISE EXCEPTION 'platform_audit_event is append-only: % is not allowed', TG_OP
    USING ERRCODE = 'restrict_violation';
END;
$$;

CREATE TRIGGER "platform_audit_event_no_update_delete"
  BEFORE UPDATE OR DELETE ON "platform_audit_event"
  FOR EACH ROW EXECUTE FUNCTION "platform_audit_event_reject_change"();

CREATE TRIGGER "platform_audit_event_no_truncate"
  BEFORE TRUNCATE ON "platform_audit_event"
  FOR EACH STATEMENT EXECUTE FUNCTION "platform_audit_event_reject_change"();

-- ---------------------------------------------------------------------------
-- Hand-written: the 4 platform roles (reference data, present in every database).
-- Permission codes and role permissions are added by a later migration.
-- ---------------------------------------------------------------------------

INSERT INTO "platform_role" ("code", "name") VALUES
  ('owner', 'Owner'),
  ('operator', 'Operator'),
  ('support', 'Support'),
  ('billing', 'Billing');
