import dotenv from "dotenv";
import { existsSync } from "node:fs";
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const apiDirectory = resolve(dirname(fileURLToPath(import.meta.url)), "../..");
const configuredPath = process.env.DOTENV_CONFIG_PATH;
const candidates = configuredPath
  ? [resolve(process.cwd(), configuredPath)]
  : [resolve(apiDirectory, ".env"), resolve(apiDirectory, "src/.env")];

const envPath = candidates.find((p) => existsSync(p)) ?? candidates[0];
dotenv.config({ path: envPath });
