// Client-side PII backstop: a second layer under the AI's containsSensitive
// flag. Scans a PDF's text (including deflate-compressed streams) for SSN/EIN
// patterns using only built-in browser APIs — NO remote code, NO dependencies,
// so it's App Store / CSP / offline safe. It can only ADD a "sensitive"
// detection, never remove one, so it strictly increases protection.
//
// Images can't be scanned client-side (no OCR without shipping a model), so
// those rely on the AI vision flag — which reads pixels directly.

const SSN_RE = /\b\d{3}-\d{2}-\d{4}\b/;                 // 123-45-6789
const EIN_RE = /\b\d{2}-\d{7}\b/;                        // 12-3456789
// A 9-digit run right after an SSN/EIN/Tax-ID label (catches un-dashed forms
// without flagging every 9-digit policy number).
const LABELED_RE =
  /(social\s*security|ssn|tax\s*id\b|tin\b|ein\b)[^0-9]{0,24}\d{3}[-\s]?\d{2}[-\s]?\d{4}\b/i;

function textHasPII(t: string): boolean {
  return SSN_RE.test(t) || EIN_RE.test(t) || LABELED_RE.test(t);
}

// Best-effort inflate of the PDF's FlateDecode streams so we can scan compressed
// text. Bounded so a huge/hostile file can't hang the UI.
async function scanCompressedStreams(bytes: Uint8Array): Promise<boolean> {
  if (typeof DecompressionStream === "undefined") return false;
  const latin1 = new TextDecoder("latin1");
  const hay = latin1.decode(bytes);
  const re = /stream\r?\n/g;
  let m: RegExpExecArray | null;
  let inflatedTotal = 0;
  let scanned = 0;
  while ((m = re.exec(hay)) && scanned < 400 && inflatedTotal < 8_000_000) {
    const start = m.index + m[0].length;
    const end = hay.indexOf("endstream", start);
    if (end < 0) continue;
    const chunk = bytes.subarray(start, end);
    if (chunk.length < 8 || chunk.length > 4_000_000) continue;
    scanned++;
    for (const fmt of ["deflate", "deflate-raw"] as const) {
      try {
        const ds = new DecompressionStream(fmt);
        const ab = await new Response(new Blob([chunk]).stream().pipeThrough(ds)).arrayBuffer();
        const txt = latin1.decode(new Uint8Array(ab));
        inflatedTotal += ab.byteLength;
        if (textHasPII(txt)) return true;
        break; // decoded ok with this format; no need to try the other
      } catch { /* wrong format or not compressed — try next / skip */ }
    }
  }
  return false;
}

/**
 * True if the file appears to contain an SSN/EIN/TIN. PDFs only (raw text +
 * compressed streams); images return false (the AI flag covers those).
 */
export async function fileHasSensitivePII(file: File): Promise<boolean> {
  const isPdf = file.type === "application/pdf" || file.name.toLowerCase().endsWith(".pdf");
  if (!isPdf) return false;
  try {
    const buf = await file.arrayBuffer();
    const bytes = new Uint8Array(buf);
    // 1) Raw pass — catches uncompressed text streams and form fields.
    if (textHasPII(new TextDecoder("latin1").decode(bytes))) return true;
    // 2) Compressed streams.
    return await scanCompressedStreams(bytes);
  } catch {
    return false; // never block a save on a scan error
  }
}
