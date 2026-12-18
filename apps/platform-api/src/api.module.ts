import { Module } from "@nestjs/common";
import { HealthModule } from "./health/health.module.js";
import { AuthModule } from "./modules/auth/auth.module.js";
import { PermissionsModule } from "./modules/permissions/permissions.module.js";
import { AuditModule } from "./modules/audit/audit.module.js";
import { TenantsModule } from "./modules/tenants/tenants.module.js";
import { PlansModule } from "./modules/plans/plans.module.js";
import { ProvisioningModule } from "./modules/provisioning/provisioning.module.js";
import { SecretsModule } from "./modules/secrets/secrets.module.js";
import { DeployModule } from "./modules/deploy/deploy.module.js";

/** Everything the HTTP API loads. */
@Module({
  imports: [
    HealthModule,
    AuthModule,
    PermissionsModule,
    AuditModule,
    TenantsModule,
    PlansModule,
    ProvisioningModule,
    SecretsModule,
    DeployModule,
  ],
})
export class ApiModule {}
