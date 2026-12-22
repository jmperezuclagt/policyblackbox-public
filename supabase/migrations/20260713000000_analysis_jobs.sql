-- Background analysis jobs: long-running AI work (employer coverage estimates,
-- future document batches) runs server-side after the edge function has already
-- responded, so the app never blocks on a 60s+ request (WKWebView fetches time
-- out at ~60s). The app starts a job, gets the id instantly, and polls.
create table if not exists public.analysis_jobs (
  id uuid primary key default gen_random_uuid(),
  uid text not null,                          -- Firebase uid of the owner (functions verify)
  type text not null,                         -- e.g. 'estimate-benefits'
  status text not null default 'processing',  -- processing | done | error
  payload jsonb,                              -- request snapshot (person profile etc.)
  result jsonb,                               -- the finished analysis payload
  error text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- RLS on with NO policies: PostgREST (anon/authenticated) can't touch it at all;
-- only edge functions using the service role read/write. Identity is enforced
-- in-function from the verified Firebase token.
alter table public.analysis_jobs enable row level security;

create index if not exists analysis_jobs_uid_idx
  on public.analysis_jobs (uid, created_at desc);
