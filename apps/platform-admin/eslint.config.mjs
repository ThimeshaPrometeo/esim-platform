import base from "@esim-platform/config/eslint";
import next from "@next/eslint-plugin-next";
import reactHooks from "eslint-plugin-react-hooks";

const config = [
  ...base,
  next.configs["core-web-vitals"],
  reactHooks.configs.flat["recommended-latest"],
];

export default config;
