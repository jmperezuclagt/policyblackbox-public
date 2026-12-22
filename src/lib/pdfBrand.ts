import jsPDF from "jspdf";
import { Capacitor } from "@capacitor/core";
import { Filesystem, Directory } from "@capacitor/filesystem";
import { Share } from "@capacitor/share";

// Official Policy Blackbox PDF branding.
export const PDF_COLORS = {
  dark: [10, 10, 10] as [number, number, number],        // #0A0A0A
  orange: [255, 81, 0] as [number, number, number],       // #FF5100
  amber: [255, 152, 26] as [number, number, number],      // #FF981A
  text: [30, 30, 30] as [number, number, number],
  muted: [120, 120, 120] as [number, number, number],
  light: [235, 235, 235] as [number, number, number],
};

// The official logo — lucide Box rendered at #FF5100 stroke-width 2,
// identical to the app/website header (128px PNG, base64).
const LOGO_PNG = "data:image/png;base64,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";

/** Draws the official logo at (x, y) with given size in mm. */
function drawLogo(doc: jsPDF, x: number, y: number, size: number) {
  doc.addImage(LOGO_PNG, "PNG", x, y, size, size);
}

// Sora — the homepage display font — embedded so PDFs match the site exactly.
// Registered under the family name "helvetica" so every existing setFont call
// (normal + bold) automatically renders in the brand font.
import { SORA_REGULAR_B64, SORA_BOLD_B64 } from "@/lib/soraFont";

export function applyBrandFonts(doc: jsPDF) {
  doc.addFileToVFS("Sora-Regular.ttf", SORA_REGULAR_B64);
  doc.addFont("Sora-Regular.ttf", "helvetica", "normal");
  doc.addFileToVFS("Sora-Bold.ttf", SORA_BOLD_B64);
  doc.addFont("Sora-Bold.ttf", "helvetica", "bold");
  doc.setFont("helvetica", "normal");
}

/**
 * Official header: dark band with the cube logo, product name, document
 * title, and an orange accent rule. Returns the y position content starts at.
 */
export function brandHeader(doc: jsPDF, title: string, subtitle?: string): number {
  applyBrandFonts(doc);
  const pageWidth = doc.internal.pageSize.getWidth();

  // Dark band
  doc.setFillColor(...PDF_COLORS.dark);
  doc.rect(0, 0, pageWidth, 34, "F");

  // Logo + wordmark
  drawLogo(doc, 14, 9, 15);
  doc.setTextColor(255, 255, 255);
  doc.setFont("helvetica", "bold");
  doc.setFontSize(20);
  doc.text("Policy Blackbox", 35, 17);
  doc.setFont("helvetica", "normal");
  doc.setFontSize(10);
  doc.setTextColor(180, 180, 180);
  doc.text(title, 35, 25);

  // Orange accent rule under the band
  doc.setFillColor(...PDF_COLORS.orange);
  doc.rect(0, 34, pageWidth, 1.2, "F");

  let y = 44;
  if (subtitle) {
    doc.setFontSize(9);
    doc.setTextColor(...PDF_COLORS.muted);
    doc.text(subtitle, 14, y);
    y += 8;
  }
  doc.setTextColor(...PDF_COLORS.text);
  return y;
}

/** Footer with page number and safekeeping note — call once after all pages exist. */
export function brandFooters(doc: jsPDF) {
  const pageWidth = doc.internal.pageSize.getWidth();
  const pageHeight = doc.internal.pageSize.getHeight();
  const total = doc.getNumberOfPages();
  for (let i = 1; i <= total; i++) {
    doc.setPage(i);
    doc.setFillColor(...PDF_COLORS.orange);
    doc.rect(0, pageHeight - 6, pageWidth, 1, "F");
    doc.setFontSize(8);
    doc.setFont("helvetica", "normal");
    doc.setTextColor(...PDF_COLORS.muted);
    doc.text("Keep this document somewhere your beneficiaries can find it.", 14, pageHeight - 9);
    doc.text(`policyblackbox.com  ·  Page ${i} of ${total}`, pageWidth - 14, pageHeight - 9, { align: "right" });
  }
}

/**
 * Export the PDF. On iOS/Android this writes the file and opens the native
 * share sheet (Save to Files, preview via Quick Look, AirDrop, print, etc.).
 * On the web it downloads the file.
 */
export async function exportPdf(doc: jsPDF, filename: string): Promise<void> {
  if (!Capacitor.isNativePlatform()) {
    doc.save(filename);
    return;
  }

  const base64 = doc.output("datauristring").split(",")[1];
  const result = await Filesystem.writeFile({
    path: filename,
    data: base64,
    directory: Directory.Cache,
  });

  await Share.share({
    title: filename,
    url: result.uri,
  });
}
