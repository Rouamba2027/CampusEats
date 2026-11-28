import dotenv from "dotenv";
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const apiDirectory = resolve(dirname(fileURLToPath(import.meta.url)), "../..");
const configuredPath = process.env.DOTENV_CONFIG_PATH;
const envPath = configuredPath
  ? resolve(process.cwd(), configuredPath)
  : resolve(apiDirectory, ".env");

dotenv.config({ path: envPath });
