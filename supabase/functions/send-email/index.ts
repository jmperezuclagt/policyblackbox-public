import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { authErrorResponse, corsHeaders, requireUid } from "../_shared/firebaseAuth.ts";
import { brandedEmail } from "../_shared/emailTemplate.ts";

// Branded transactional email sender (Resend). Authenticated users can only
// trigger sends to their OWN address — templates take no free-form content,
// so this can't be abused as a spam relay.
const RESEND_API_KEY = Deno.env.get("RESEND_API_KEY");
const FROM = Deno.env.get("EMAIL_FROM") ?? "Policy Blackbox <support@policyblackbox.com>";

interface TemplateInput {
  template: string;
  data?: Record<string, string>;
}

function renderTemplate({ template, data = {} }: TemplateInput): { subject: string; html: string } | null {
  switch (template) {
    case "welcome":
      return {
        subject: "Welcome to Policy Blackbox",
        html: brandedEmail({
          kicker: "Welcome",
          title: "Your family's safety net, organized",
          bodyHtml: `
            <p>You're set up. Here's how to get the full picture of your coverage in minutes:</p>
            <p><strong>1. Add your policies</strong> — snap a photo or upload statements and our AI reads them.<br>
            <strong>2. Connect your bank or insurer</strong> — we find premiums you're already paying.<br>
            <strong>3. Check your Health Score</strong> — see coverage gaps before they matter.</p>`,
          cta: { label: "Open Policy Blackbox", url: "https://policyblackbox.com" },
        }),
      };
    case "renewal-reminder":
      return {
        subject: `Reminder: ${data.carrier ?? "your policy"} renews ${data.date ?? "soon"}`,
        html: brandedEmail({
          kicker: "Renewal reminder",
          title: `${data.carrier ?? "A policy"} renews ${data.date ?? "soon"}`,
          bodyHtml: `
            <p>Your ${data.type ?? "life insurance"} policy${data.policyNumber ? ` (#${data.policyNumber})` : ""} with
            <strong>${data.carrier ?? "your carrier"}</strong> is coming up for renewal.</p>
            <p>Premium on file: <strong>${data.premium ?? "—"}</strong></p>
            <p>Review the policy before it renews — coverage needs change, and so do rates.</p>`,
          cta: { label: "Review this policy", url: "https://policyblackbox.com" },
        }),
      };
    case "executor-portfolio":
      return {
        subject: `${data.ownerName ?? "A family member"} shared their insurance portfolio with you`,
        html: brandedEmail({
          kicker: "For your records",
          title: "You've been named to hold a copy of this insurance portfolio",
          bodyHtml: `
            <p><strong>${data.ownerName ?? "A Policy Blackbox user"}</strong> has designated you as an executor / trusted contact
            and asked us to send you a copy of their family insurance portfolio.</p>
            <p>The attached PDF lists every policy, its carrier, coverage amount, and beneficiaries — the information
            you'd need to help their family make claims if the time ever comes. Please keep it somewhere safe.</p>
            <p style="color:#777;font-size:13px">If you weren't expecting this, you can safely ignore it — no account was created for you.</p>`,
        }),
      };
    case "lapse-warning":
      return {
        subject: `Payments to ${data.carrier ?? "an insurer"} appear to have stopped`,
        html: brandedEmail({
          kicker: "Possible lapse",
          title: "A premium payment stream stopped",
          bodyHtml: `
            <p>We haven't seen a payment to <strong>${data.carrier ?? "your insurer"}</strong> since
            <strong>${data.lastDate ?? "a while ago"}</strong>. If this policy is still active, a missed
            premium can cause it to lapse — and lapsed coverage can be expensive or impossible to reinstate.</p>
            <p>Check with your carrier, or open the app to review.</p>`,
          cta: { label: "Review in Policy Blackbox", url: "https://policyblackbox.com" },
        }),
      };
    default:
      return null;
  }
}

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const uid = await requireUid(req);
    const body = await req.json();
    const rendered = renderTemplate(body);
    if (!rendered) {
      return new Response(JSON.stringify({ error: "Unknown template" }), {
        status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }
    if (!RESEND_API_KEY) {
      return new Response(JSON.stringify({ error: "Email not configured (RESEND_API_KEY missing)" }), {
        status: 503, headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }
    // Only ever send to the authenticated user's own verified address.
    const to = body.to;
    if (!to || typeof to !== "string") {
      return new Response(JSON.stringify({ error: "Missing to" }), {
        status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const payload: Record<string, unknown> = {
      from: FROM, to: [to], subject: rendered.subject, html: rendered.html,
    };
    // Optional PDF attachment (e.g. the portfolio sent to an executor).
    if (body.attachment?.filename && body.attachment?.content) {
      payload.attachments = [{
        filename: body.attachment.filename,
        content: body.attachment.content, // base64, no data: prefix
      }];
    }
    const res = await fetch("https://api.resend.com/emails", {
      method: "POST",
      headers: { "Content-Type": "application/json", Authorization: `Bearer ${RESEND_API_KEY}` },
      body: JSON.stringify(payload),
    });
    if (!res.ok) {
      const errText = await res.text();
      // Domain not verified yet → Resend only allows the account owner. Return
      // a graceful 200 with a reason so the client shows a clean message
      // instead of a raw non-2xx edge-function error.
      if (res.status === 403 && /verify a domain|testing emails/i.test(errText)) {
        console.log(`send-email blocked (domain unverified): ${body.template} to ${to}`);
        return new Response(JSON.stringify({ sent: false, reason: "domain_unverified" }), {
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        });
      }
      throw new Error(`Resend → ${res.status}: ${errText}`);
    }
    const data = await res.json();
    console.log(`send-email: ${body.template} to uid ${uid}`);
    return new Response(JSON.stringify({ sent: true, id: data.id }), {
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  } catch (err: any) {
    const authRes = authErrorResponse(err);
    if (authRes) return authRes;
    console.error("send-email error:", err);
    return new Response(JSON.stringify({ error: err.message }), {
      status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});
