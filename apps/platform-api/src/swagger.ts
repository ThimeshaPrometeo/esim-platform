import type { INestApplication } from "@nestjs/common";
import { DocumentBuilder, SwaggerModule } from "@nestjs/swagger";

/**
 * API documentation: the page is at /docs and the OpenAPI file at /docs-json.
 * Off unless SWAGGER_ENABLED=true, so a live server does not expose it by accident.
 */
export function setupSwagger(app: INestApplication): void {
  if (process.env.SWAGGER_ENABLED !== "true") return;

  const config = new DocumentBuilder()
    .setTitle("eSIM platform API")
    .setDescription("Used only by our own staff, through the platform admin app.")
    .setVersion("0.0.0")
    .build();

  SwaggerModule.setup("docs", app, () => SwaggerModule.createDocument(app, config));
}
