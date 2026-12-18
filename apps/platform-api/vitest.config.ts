import { defineConfig } from "vitest/config";

// Unit tests only. Database tests run with vitest.integration.config.ts.
export default defineConfig({
  test: {
    include: ["test/**/*.test.ts", "src/**/*.test.ts"],
    exclude: ["test/integration/**", "**/node_modules/**"],
  },
});
