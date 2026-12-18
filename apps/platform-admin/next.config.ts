import path from "node:path";
import type { NextConfig } from "next";

const config: NextConfig = {
  // a self-contained server build, used by the container image
  output: "standalone",
  outputFileTracingRoot: path.join(import.meta.dirname, "../.."),
  poweredByHeader: false,
  // stop `next dev` from adding its own instruction files to the repo
  agentRules: false,
  experimental: { agentUpgrade: false },
};

export default config;
