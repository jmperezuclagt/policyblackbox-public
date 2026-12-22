# Policy Blackbox

**Policy Blackbox** helps households understand their life insurance. Upload policy documents, paystubs, or W-2s, or just name your employer, and get an AI-extracted, deduplicated coverage portfolio: who is insured, for how much, who pays, what is missing, and a shareable emergency summary.

Live app: [www.policyblackbox.com](https://www.policyblackbox.com) (also available on iOS).

## Features

- **Document analysis**: AI extraction of policies from uploaded PDFs, images, paystubs, and W-2s.
- **Employer estimates**: look up likely employer-provided group life / AD&D coverage from public filings (DOL Form 5500 and plan documents).
- **Bank connection**: optional read-only Plaid link to spot insurance premium payments.
- **Full Picture**: reconciles estimates, paystubs, documents, and manual entries into one deduplicated view per household member.
- **Health Score and Insights**: coverage-gap checks and plain-language suggestions.
- **Privacy by design**: documents flagged as containing an SSN/EIN are never stored (AI flag plus a server-side regex backstop); stored documents are owner-only and served through authenticated access.

## Stack

| Layer | Technology |
|---|---|
| Frontend | React 18, Vite, TypeScript, Tailwind CSS, shadcn/ui |
| Mobile | Capacitor 8 (iOS) |
| Auth, database, storage | Firebase Auth, Cloud Firestore, Firebase Storage (owner-only rules in `storage.rules`) |
| Backend | Supabase Edge Functions (Deno) for AI document analysis (Anthropic), Plaid, transactional email, and background analysis jobs |
| Subscriptions | RevenueCat |
| Hosting | Vercel |

## Project layout

```
src/                  React app (pages, components, hooks, lib)
supabase/functions/   Supabase Edge Functions
supabase/migrations/  Database schema and SQL functions
supabase/scripts/     Data ingestion and employer-benefit research scripts
ios/                  Capacitor iOS project
evals/                Document-extraction, intake, and portfolio-merge evals
docs/                 Security policy
```

## Getting started

Requires Node.js 22.

```sh
npm install
cp .env.example .env.local   # then fill in your own values
npm run dev                  # start the web dev server
```

### Environment variables

The client reads these `VITE_*` variables (see `.env.example`):

| Variable | Purpose |
|---|---|
| `VITE_SUPABASE_URL` | Supabase project URL |
| `VITE_SUPABASE_PUBLISHABLE_KEY` | Supabase publishable (anon) key |
| `VITE_SUPABASE_PROJECT_ID` | Supabase project ref |
| `VITE_PLAID_CLIENT_ID` | Plaid client ID (enables bank connection) |
| `VITE_PLAID_ENV` | `sandbox` or `production` |
| `VITE_REVENUECAT_IOS_KEY` | RevenueCat public iOS SDK key (optional) |

Server-side secrets used by the Edge Functions (for example `ANTHROPIC_API_KEY`, `SUPABASE_SERVICE_ROLE_KEY`, `PLAID_SECRET`, `RESEND_API_KEY`) are configured as Supabase function secrets and never belong in client env files.

## Scripts

```sh
npm run dev                              # web dev server
npm run build                            # production build
npm run test                             # vitest unit tests
npx tsc -p tsconfig.app.json --noEmit    # typecheck
npm run lint                             # eslint
npm run ios:sync                         # build and sync into the iOS project
```

## Evals

`evals/` contains document-extraction, intake, and portfolio-merge evaluations that run against deployed endpoints using generated synthetic corpora. See `evals/README.md`.

## Security

See `docs/SECURITY-POLICY.md`.
