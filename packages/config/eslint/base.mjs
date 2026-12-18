import js from "@eslint/js";
import prettier from "eslint-config-prettier";
import globals from "globals";
import tseslint from "typescript-eslint";

/** Lint rules shared by every app and package. */
export default tseslint.config(
  { ignores: ["dist/**", ".next/**", "coverage/**", ".turbo/**", "next-env.d.ts"] },
  js.configs.recommended,
  ...tseslint.configs.recommended,
  { languageOptions: { globals: globals.node } },
  prettier,
);
