import { defineConfig } from "vitest/config";

// Database tests. They need DATABASE_URL (a Postgres user that may create databases)
// and build their own throwaway database from all migrations.
export default defineConfig({
  test: {
    include: ["test/integration/**/*.int.test.ts"],
    testTimeout: 30_000,
    hookTimeout: 120_000,
    fileParallelism: false,
  },
});
