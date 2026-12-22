// Official Policy Blackbox email chrome — mirrors the PDF export branding
// (#0A0A0A band, #FF5100 accent rule, Helvetica). Table-based layout with
// inline styles so it renders identically in Gmail, Outlook, and Apple Mail.

const ORANGE = "#FF5100";
const DARK = "#0A0A0A";
// Homepage display font with email-safe fallback; Apple Mail and most
// non-Gmail clients render Sora, others fall back to Helvetica.
const FONT = `'Sora',Helvetica,Arial,sans-serif`;
// The real cube logo, served from the live site (data URIs are stripped by Gmail).
const LOGO_URL = "https://www.policyblackbox.com/apple-touch-icon.png";

export interface BrandedEmailOptions {
  /** Small line above the title, e.g. "Policy Blackbox" section label */
  kicker?: string;
  title: string;
  /** Inner HTML of the body — <p>, <table>, <a> with inline styles */
  bodyHtml: string;
  /** Primary call-to-action */
  cta?: { label: string; url: string };
  /** Extra footer line (e.g. unsubscribe link for marketing sends) */
  footerHtml?: string;
}

export function brandedEmail(opts: BrandedEmailOptions): string {
  const cta = opts.cta
    ? `<table role="presentation" cellpadding="0" cellspacing="0" style="margin:28px auto 8px;">
        <tr><td style="border-radius:10px;background:${ORANGE};">
          <a href="${opts.cta.url}" target="_blank"
             style="display:inline-block;padding:13px 34px;font-family:${FONT};font-size:15px;font-weight:bold;color:#ffffff;text-decoration:none;border-radius:10px;">
            ${opts.cta.label}
          </a>
        </td></tr>
      </table>`
    : "";

  return `<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <style>@import url('https://fonts.googleapis.com/css2?family=Sora:wght@400;700&display=swap');</style>
</head>
<body style="margin:0;padding:0;background:#f4f4f5;">
  <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background:#f4f4f5;padding:24px 12px;">
    <tr><td align="center">
      <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="max-width:560px;">

        <!-- Header band -->
        <tr><td style="background:${DARK};border-radius:14px 14px 0 0;padding:22px 28px;">
          <table role="presentation" cellpadding="0" cellspacing="0"><tr>
            <td style="width:30px;"><img src="${LOGO_URL}" width="30" height="30" alt="" style="display:block;border-radius:7px;"></td>
            <td style="padding-left:10px;font-family:${FONT};font-size:19px;font-weight:bold;color:#ffffff;letter-spacing:-0.2px;">
              Policy Blackbox
            </td>
          </tr></table>
        </td></tr>
        <tr><td style="height:3px;background:${ORANGE};font-size:0;line-height:0;">&nbsp;</td></tr>

        <!-- Body card -->
        <tr><td style="background:#ffffff;padding:32px 28px;border-radius:0 0 14px 14px;">
          ${opts.kicker ? `<p style="margin:0 0 6px;font-family:${FONT};font-size:11px;font-weight:bold;letter-spacing:1px;text-transform:uppercase;color:${ORANGE};">${opts.kicker}</p>` : ""}
          <h1 style="margin:0 0 16px;font-family:${FONT};font-size:22px;color:#111111;">${opts.title}</h1>
          <div style="font-family:${FONT};font-size:14px;line-height:1.65;color:#333333;">
            ${opts.bodyHtml}
          </div>
          ${cta}
        </td></tr>

        <!-- Footer -->
        <tr><td style="padding:18px 28px;text-align:center;">
          <p style="margin:0;font-family:${FONT};font-size:11px;color:#999999;">
            Policy Blackbox · Keep this somewhere your beneficiaries can find it<br>
            <a href="https://policyblackbox.com" style="color:#999999;">policyblackbox.com</a>
          </p>
          ${opts.footerHtml ? `<p style="margin:8px 0 0;font-family:${FONT};font-size:11px;color:#999999;">${opts.footerHtml}</p>` : ""}
        </td></tr>

      </table>
    </td></tr>
  </table>
</body>
</html>`;
}
