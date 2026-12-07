import { readFile } from "node:fs/promises";
import path from "node:path";

function escapePdfText(value: string) {
  return value.replace(/\\/g, "\\\\").replace(/\(/g, "\\(").replace(/\)/g, "\\)");
}

function createPdf(markdown: string) {
  const lines = markdown.replace(/\r/g, "").split("\n").flatMap((line) => {
    const clean = line.replace(/^#{1,6}\s*/, "").replace(/\*\*/g, "").replace(/`/g, "");
    if (!clean.trim()) return [""];
    const words = clean.split(/\s+/);
    const wrapped: string[] = [];
    let current = "";
    for (const word of words) {
      if ((current + " " + word).trim().length > 100) {
        wrapped.push(current);
        current = word;
      } else current = `${current} ${word}`.trim();
    }
    if (current) wrapped.push(current);
    return wrapped;
  });
  const pages: string[][] = [];
  for (let index = 0; index < lines.length; index += 48) pages.push(lines.slice(index, index + 48));
  const objects: string[] = [];
  objects.push("<< /Type /Catalog /Pages 2 0 R >>");
  objects.push(`<< /Type /Pages /Kids [${pages.map((_, index) => `${4 + index * 2} 0 R`).join(" ")}] /Count ${pages.length} >>`);
  objects.push("<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>");
  pages.forEach((page, index) => {
    const content = ["BT", "/F1 9 Tf", "48 760 Td", "12 TL", ...page.map((line) => `(${escapePdfText(line)}) Tj T*`), "ET"].join("\n");
    objects.push(`<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Resources << /Font << /F1 3 0 R >> >> /Contents ${5 + index * 2} 0 R >>`);
    objects.push(`<< /Length ${Buffer.byteLength(content, "latin1")} >>\nstream\n${content}\nendstream`);
  });
  let pdf = "%PDF-1.4\n";
  const offsets = [0];
  objects.forEach((object, index) => {
    offsets.push(Buffer.byteLength(pdf, "latin1"));
    pdf += `${index + 1} 0 obj\n${object}\nendobj\n`;
  });
  const xref = Buffer.byteLength(pdf, "latin1");
  pdf += `xref\n0 ${objects.length + 1}\n0000000000 65535 f \n`;
  offsets.slice(1).forEach((offset) => { pdf += `${String(offset).padStart(10, "0")} 00000 n \n`; });
  pdf += `trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\nstartxref\n${xref}\n%%EOF`;
  return Buffer.from(pdf, "latin1");
}

export async function GET() {
  const manual = await readFile(path.join(process.cwd(), "public", "USER_MANUAL.md"), "utf8");
  return new Response(createPdf(manual), {
    headers: {
      "Content-Type": "application/pdf",
      "Content-Disposition": 'attachment; filename="omnipos-user-manual.pdf"',
      "Cache-Control": "no-store",
    },
  });
}
