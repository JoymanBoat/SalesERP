import { readFile } from "node:fs/promises";
import path from "node:path";

export async function GET() {
  try {
    const manual = await readFile(path.join(process.cwd(), "public", "USER_MANUAL.md"), "utf8");
    return Response.json({ content: manual });
  } catch (error) {
    console.error("Failed to read USER_MANUAL.md:", error);
    return Response.json({ error: "Failed to load manual content" }, { status: 500 });
  }
}
