import { serve } from "https://deno.land/std@0.168.0/http/server.ts";

// First-party logo proxy: browser ad-blockers block favicon services
// (icons.duckduckgo.com, gstatic) wholesale, which blanked every carrier logo.
// Serving them from our own domain sidesteps that, with long-lived caching.
const DOMAIN_RE = /^[a-z0-9-]+(\.[a-z0-9-]+)+$/;

serve(async (req) => {
  const domain = (new URL(req.url).searchParams.get("domain") ?? "").toLowerCase();
  if (!DOMAIN_RE.test(domain) || domain.length > 60) {
    return new Response("bad domain", { status: 400 });
  }
  const sources = [
    `https://icons.duckduckgo.com/ip3/${domain}.ico`,
    `https://t2.gstatic.com/faviconV2?client=SOCIAL&type=FAVICON&fallback_opts=TYPE,SIZE,URL&url=https://${domain}&size=128`,
  ];
  for (const src of sources) {
    try {
      const res = await fetch(src);
      if (res.ok) {
        const body = await res.arrayBuffer();
        if (body.byteLength > 50) {
          return new Response(body, {
            headers: {
              "Content-Type": res.headers.get("content-type") ?? "image/x-icon",
              "Cache-Control": "public, max-age=604800, immutable",
              "Access-Control-Allow-Origin": "*",
            },
          });
        }
      }
    } catch { /* try next source */ }
  }
  return new Response("not found", { status: 404 });
});
