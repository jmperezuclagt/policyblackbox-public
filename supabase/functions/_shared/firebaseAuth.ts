import { createRemoteJWKSet, jwtVerify } from "https://esm.sh/jose@5";

const FIREBASE_PROJECT_ID = "policy-blackbox";

const JWKS = createRemoteJWKSet(
  new URL("https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com"),
);

export const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type, x-firebase-token",
};

/**
 * Verifies the Firebase ID token sent by the app in the x-firebase-token
 * header and returns the authenticated user's uid. Every identity-scoped
 * request must derive the user from this — never from the request body.
 * Throws AuthError (401) if the token is missing, invalid, or expired.
 */
export class AuthError extends Error {}

export async function requireUid(req: Request): Promise<string> {
  const token = req.headers.get("x-firebase-token");
  if (!token) throw new AuthError("Missing auth token");
  try {
    const { payload } = await jwtVerify(token, JWKS, {
      issuer: `https://securetoken.google.com/${FIREBASE_PROJECT_ID}`,
      audience: FIREBASE_PROJECT_ID,
    });
    if (!payload.sub) throw new AuthError("Token has no subject");
    return payload.sub;
  } catch (err) {
    if (err instanceof AuthError) throw err;
    throw new AuthError("Invalid auth token");
  }
}

export function authErrorResponse(err: unknown): Response | null {
  if (!(err instanceof AuthError)) return null;
  return new Response(JSON.stringify({ error: err.message }), {
    status: 401,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}
