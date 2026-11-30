import { resolve } from "node:path";
import { fileURLToPath } from "node:url";

export const uploadsDirectory = process.env.UPLOADS_DIR
  ? resolve(process.env.UPLOADS_DIR)
  : fileURLToPath(new URL("../../uploads/", import.meta.url));
