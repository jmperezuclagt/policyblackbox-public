import { serve } from "https://deno.land/std@0.168.0/http/server.ts";

// Registered as the Plaid OAuth redirect_uri (Plaid's dashboard only accepts
// https:// URLs). Used during app-to-app bank OAuth; sends the browser back
// into the app via the policyblackbox:// scheme, passing the query through.
// A 302 (not an HTML page) because Supabase serves function HTML as
// text/plain with a sandbox CSP on *.supabase.co domains.
serve((req) => {
  const query = new URL(req.url).search;
  return new Response(null, {
    status: 302,
    headers: { Location: `policyblackbox://plaid-oauth${query}` },
  });
});
