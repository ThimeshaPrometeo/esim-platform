import { Module } from "@nestjs/common";
import { KeepAliveService } from "./keep-alive.service.js";
import { AuditModule } from "./modules/audit/audit.module.js";
import { TenantsModule } from "./modules/tenants/tenants.module.js";
import { ProvisioningModule } from "./modules/provisioning/provisioning.module.js";
import { SecretsModule } from "./modules/secrets/secrets.module.js";
import { DeployModule } from "./modules/deploy/deploy.module.js";

/** Everything the provisioning worker loads. */
@Module({
  imports: [AuditModule, TenantsModule, ProvisioningModule, SecretsModule, DeployModule],
  providers: [KeepAliveService],
})
export class WorkerModule {}
