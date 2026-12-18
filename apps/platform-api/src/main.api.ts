import "reflect-metadata";
import { NestFactory } from "@nestjs/core";
import { ApiModule } from "./api.module.js";
import { setupSwagger } from "./swagger.js";

const app = await NestFactory.create(ApiModule);
app.enableShutdownHooks();
setupSwagger(app);
await app.listen(process.env.PORT ?? 5000);
