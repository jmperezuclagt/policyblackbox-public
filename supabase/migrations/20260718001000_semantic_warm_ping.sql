-- Keep the resolve-employer-semantic edge function warm.
--
-- The semantic tier now fires on WEAK letter-matches (top score < 300), not
-- just empty results, so its cold-start (500ms-2s for the gte-small session)
-- would be felt far more often. A pg_cron ping every 5 minutes keeps a worker
-- resident; the function short-circuits queries under 2 chars, so the ping
-- body ("hi") costs one embedding of a 2-char string and returns immediately.

CREATE EXTENSION IF NOT EXISTS pg_cron;
CREATE EXTENSION IF NOT EXISTS pg_net;

SELECT cron.schedule(
  'warm-resolve-employer-semantic',
  '*/5 * * * *',
  $$
  SELECT net.http_post(
    url     := 'https://xkmluwbtzbpihlzvczdd.supabase.co/functions/v1/resolve-employer-semantic',
    headers := '{"Content-Type": "application/json"}'::jsonb,
    body    := '{"q": "warm ping", "limit": 1}'::jsonb,
    timeout_milliseconds := 8000
  );
  $$
);
