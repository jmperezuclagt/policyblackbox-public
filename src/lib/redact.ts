// Hard safety net: SSNs and EINs / Tax IDs must NEVER be shown anywhere in the
// app, even if a document parse accidentally surfaces one. The prompts are told
// not to emit them; this scrubs any user-facing string as a last line of
// defense before it renders.

const PATTERNS: RegExp[] = [
  // Formatted SSN 123-45-6789
  /\b\d{3}-\d{2}-\d{4}\b/g,
  // Formatted EIN 12-3456789
  /\b\d{2}-\d{7}\b/g,
  // Labeled SSN / EIN / Tax ID followed by digits (with or without dashes)
  /\b(ssn|social security(?:\s*(?:no|number|#))?|ein|tax\s*id|taxpayer\s*id|tin)\b\s*[:#]?\s*\d[\d-]{5,}/gi,
  // Bare 9-digit run that isn't part of a longer number (likely an SSN/EIN)
  /(?<!\d)\d{9}(?!\d)/g,
];

/** Replace any SSN/EIN-looking value in a string with a redaction marker. */
export function redactSensitive(input: string | null | undefined): string {
  if (!input) return "";
  let out = input;
  for (const rx of PATTERNS) {
    out = out.replace(rx, (m) => {
      // Keep any leading label word, redact the numeric part.
      const label = m.match(/^[a-z ]+/i)?.[0] ?? "";
      return label ? `${label}•••••••••` : "•••••••••";
    });
  }
  return out;
}
