import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { create, getNumericDate } from "https://deno.land/x/djwt@v2.9.1/mod.ts";
import { authErrorResponse, corsHeaders, requireUid } from "../_shared/firebaseAuth.ts";
import { brandedEmail } from "../_shared/emailTemplate.ts";

// Sends the email-verification link through OUR branded Resend template instead
// of Firebase's plain-text default. Generates the link with the Firebase Admin
// REST API (service-account signed), so it needs FIREBASE_SERVICE_ACCOUNT (the
// downloaded service-account JSON) in the vault. Falls back gracefully: if the
// service account isn't set, returns 501 and the client uses Firebase's built-in
// sendEmailVerification.
const RESEND_API_KEY = Deno.env.get("RESEND_API_KEY");
// policyblackbox.com is a verified Resend domain — send officially from it,
// never from Resend's onboarding@resend.dev test address (looks like spam).
const FROM = Deno.env.get("EMAIL_FROM") ?? "Policy Blackbox <support@policyblackbox.com>";
const SA_RAW = Deno.env.get("FIREBASE_SERVICE_ACCOUNT");

async function accessToken(sa: any): Promise<string> {
  // Import the PEM private key for RS256 signing.
  const pem = sa.private_key.replace(/\\n/g, "\n");
  const der = Uint8Array.from(atob(pem.replace(/-----[^-]+-----/g, "").replace(/\s/g, "")), c => c.charCodeAt(0));
  const key = await crypto.subtle.importKey(
    "pkcs8", der, { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" }, false, ["sign"],
  );
  const jwt = await create(
    { alg: "RS256", typ: "JWT" },
    {
      iss: sa.client_email,
      scope: "https://www.googleapis.com/auth/identitytoolkit",
      aud: "https://oauth2.googleapis.com/token",
      exp: getNumericDate(3600),
      iat: getNumericDate(0),
    },
    key,
  );
  const res = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: `grant_type=urn:ietf:params:oauth:grant-type:jwt-bearer&assertion=${jwt}`,
  });
  const data = await res.json();
  if (!data.access_token) throw new Error("Failed to get access token");
  return data.access_token;
}

serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  try {
    await requireUid(req);
    const { email } = await req.json();
    if (!email) {
      return new Response(JSON.stringify({ error: "Missing email" }), {
        status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }
    if (!SA_RAW || !RESEND_API_KEY) {
      // Not configured yet — client falls back to Firebase's built-in email.
      return new Response(JSON.stringify({ error: "not_configured" }), {
        status: 501, headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const sa = JSON.parse(SA_RAW);
    const token = await accessToken(sa);

    // Generate (don't send) the verification link via the Identity Toolkit admin API.
    const oobRes = await fetch(
      `https://identitytoolkit.googleapis.com/v1/accounts:sendOobCode`,
      {
        method: "POST",
        headers: {
          "Authorization": `Bearer ${token}`,
          "Content-Type": "application/json",
          "x-goog-user-project": sa.project_id,
        },
        body: JSON.stringify({ requestType: "VERIFY_EMAIL", email, returnOobLink: true }),
      },
    );
    const oob = await oobRes.json();
    if (!oob.oobLink) throw new Error(`No oobLink: ${JSON.stringify(oob).slice(0, 200)}`);

    const html = brandedEmail({
      kicker: "Confirm your email",
      title: "Verify your email to secure your account",
      bodyHtml: `
        <p>Welcome to Policy Blackbox. Confirm this is your email address so we can
        keep your account — and your family's coverage information — secure.</p>
        <p>This link expires in a few hours. If you didn't create an account, you can ignore this.</p>`,
      cta: { label: "Verify my email", url: oob.oobLink },
    });

    const send = await fetch("https://api.resend.com/emails", {
      method: "POST",
      headers: { "Content-Type": "application/json", Authorization: `Bearer ${RESEND_API_KEY}` },
      body: JSON.stringify({ from: FROM, to: [email], subject: "Verify your email — Policy Blackbox", html }),
    });
    if (!send.ok) throw new Error(`Resend → ${send.status}: ${await send.text()}`);

    return new Response(JSON.stringify({ sent: true }), {
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  } catch (err: any) {
    const authRes = authErrorResponse(err);
    if (authRes) return authRes;
    console.error("send-verification-email error:", err);
    return new Response(JSON.stringify({ error: err.message }), {
      status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});
