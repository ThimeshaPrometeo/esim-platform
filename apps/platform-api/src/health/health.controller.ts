import { Controller, Get } from "@nestjs/common";
import { ApiOkResponse, ApiOperation, ApiProperty, ApiTags } from "@nestjs/swagger";

export class HealthResponse {
  @ApiProperty({ type: String, enum: ["ok"], example: "ok" })
  status!: "ok";
}

@ApiTags("health")
@Controller("health")
export class HealthController {
  @Get()
  @ApiOperation({ summary: "Check that the API is running" })
  @ApiOkResponse({ type: HealthResponse })
  check(): HealthResponse {
    return { status: "ok" };
  }
}
