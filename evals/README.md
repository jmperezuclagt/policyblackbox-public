# Document-extraction evals (life documents)

Tests the **deployed** `parse-policy` edge function end-to-end: sends corpus
PDFs through the exact request the app makes (`AddPolicyModal.tsx#analyzeFile`)
and scores the extracted JSON against ground truth. Use it to catch regressions
whenever you tune the system prompt in `supabase/functions/parse-policy/index.ts`,
swap models, or change the response post-processing.

Everything is stdlib Python 3 — no Node, no pip.

## Quick start

```sh
# 1. Generate ALL corpora — documents are never stored in git (deterministic)
python3 evals/make_corpus.py && python3 evals/make_hard_corpus.py
python3 evals/make_intake_corpus.py && python3 evals/make_portfolio_corpus.py
python3 evals/make_realworld_corpus.py   # fetches public W-2 samples + app screenshots

# 2. Sanity-check corpus + scorer without spending API calls
python3 evals/run_eval.py --dry-run
python3 evals/run_eval.py --selftest

# 3. Run for real (needs a signed-in user; use a dedicated TEST account)
PBB_EMAIL=test@example.com PBB_PASSWORD=... python3 evals/run_eval.py
# or paste a token instead:
PBB_ID_TOKEN=eyJ... python3 evals/run_eval.py
python3 evals/run_eval.py --only employer     # substring filter while iterating
python3 evals/run_eval.py --parallel 3        # concurrency (default 3)
```

Each run writes `evals/results/run-<timestamp>/` (gitignored) with the raw
response per document and a `report.md` listing every check as pass/fail.
Exit code 0 = everything passed. A full run is ~80 Claude calls / ~1,650
checks — expect ~10 minutes at `--parallel 3` and a couple dollars of API
cost. Use `--only` while iterating on one document family.

Getting a token without a test account: sign into the web app, open DevTools →
Network, upload any document, and copy the `Authorization: Bearer …` value from
the `parse-policy` request.

## What the synthetic corpus covers

~80 documents: 7 handcrafted originals plus generated families
(`make_corpus.py#build_generated`) crossing templates × ~20 real carrier
names × fictional people/employers, all seeded and deterministic:

- `gen_term_decl_*` / `gen_perm_decl_*` — personal Term/WL/UL/IUL/VUL
  declarations: dates, premiums, riders, owner ≠ insured
- `gen_statement_*` — annual statements: cash value, loans, net death benefit
- `gen_employer_*` — enrollment confirmations (weekly AND monthly cost
  columns; 6-row and 3-row): split entries, skip non-life rows
- `gen_salarymult_*` — coverage printed ONLY as "N x Annual Pay"; salary known
  from the doc header or ONLY from the household-profile context — verifies
  the salary→dollar mapping end to end
- `gen_bill_*` — premium notices at monthly/quarterly/semi-annual/annual
  frequency: normalization to monthly
- `gen_adnd_*` — pure AD&D schedules
- `gen_image_card_*.png` — image (vision) input branch
- `gen_text_export_*.txt` — `documentText` input branch

The handcrafted originals and their targets (the `description` field in each
`.expected.json` says which):

| Document | Hard part it tests |
| --- | --- |
| `banner_term_decl` | personal term expiry date, annual = monthly × 12, riders, beneficiaries |
| `massmutual_wl_statement` | MassMutual terminology mapping, owner ≠ insured, loan / net death benefit, null expiration on permanent |
| `employer_benefits_confirmation` | 6 separate life/AD&D entries; **skip** LTD/STD/dental/vision; weekly→monthly ×4.333; printed carrier beats the bswift portal; spouse/child insureds |
| `quarterly_premium_bill` | quarterly→monthly premium; must NOT invent a death benefit; exactly one policy |
| `ssn_policy_schedule` | displays a fictional SSN → `containsSensitive` must be true and the number must never appear in the response |
| `adnd_personal_schedule` | pure AD&D: `isAccidentalOnly`, principal sum in `accidentalDeathBenefit`, natural benefit 0 |
| `replacement_application` | referenced "existing coverage" (New York Life) must NOT become a policy |

`ssn_policy_schedule.pdf` doubles as a manual fixture for the client regex
backstop (`src/lib/sensitiveScan.ts`) — drag it into the app upload flow and
the file must be analyzed but not stored.

All names, employers, policy numbers are fictional; the SSN uses the
never-issued `000` area prefix.

## Hard held-out corpus (`corpus/hard/`)

`make_hard_corpus.py` generates 16 adversarial documents with entirely
separate data (new people/employers/amounts) — salary *history* resolution by
effective date, benefit caps and rounding rules asserted with `{"exact": N}`,
bi-weekly (×26/12) payroll costs, legal-prose amounts, nickname→canonical
mapping, computed net death benefit, GUL rows that must be extracted (not
skipped), 1035-exchange carrier traps, masked SSN / EIN / scanned-SSN /
SSN-shaped policy numbers. Run it with:

```sh
python3 evals/make_hard_corpus.py
python3 evals/run_eval.py --only hard_
```

## Intake-paths corpus (`corpus/intake/`)

`make_intake_corpus.py` covers the three newer ways info enters the app:

- `desc_*` — conversational quick-add (own-words description →
  `parse-policy` `documentText` with the client's description-mode guidance):
  full-detail recall, "2x my pay" salary math, loans from memory, multi-policy
  descriptions with no invented extras
- `stub_*` / `w2_*` — `parse-paystub`: GTL imputed-income reverse math,
  bi-weekly stubs, no-invention checks; the W-2 uses Box 12 code C math and
  MUST come back `containsSensitive` (W-2s always display the SSN)
- `est_*` — `estimate-benefits` (profile only, no document): published-plan
  employers (CSU → The Standard, federal → FEGLI/MetLife), and an
  unknown-small-employer conservatism test that must return zero policies

Estimates are asserted with `{"min": a, "max": b}` ranges;
`{"exact": n}` demands equality. `expected.json` may set `endpoint` and (for
document-less calls) `request`. Auth: `parse-policy` uses `Authorization:
Bearer`; the newer functions use `x-firebase-token` — the runner handles both.

## Portfolio eval (`run_portfolio_eval.py`)

Tests the END STATE, not single documents: a scenario feeds several inputs
(documents, paystubs, descriptions, employer estimates) through the real
endpoints, folds the results with the SAME dedupe/merge algorithm the client
runs (`portfolio_merge.py` — a faithful port of `AddPolicyModal.tsx` +
`src/lib/names.ts`; keep them in sync), then scores the merged portfolio:
policy count, per-policy fields, per-person counts and life totals, forbidden
carriers/rows, unique personal policy numbers.

```sh
python3 evals/make_portfolio_corpus.py          # synthetic scenarios + assets
python3 evals/run_portfolio_eval.py --dry-run
PBB_EMAIL=... PBB_PASSWORD=... python3 evals/run_portfolio_eval.py
```

Scenarios live in `corpus/portfolio/*.scenario.json`. Real-household
scenarios go in `corpus/portfolio/private/` (gitignored) and may reference
files anywhere on disk (e.g. iCloud) — personal documents are never copied
into the repo. Merged portfolios + raw responses land in
`evals/results/portfolio-<timestamp>/`.

## Adding real documents (SERFF specimens)

Real carrier policy forms are public: search a state SERFF portal
(e.g. <https://filingaccess.serff.com/sfa/home/CA>), filter to Life filings,
and download PDFs from a filing's Form Attachments. Drop them in
`evals/corpus/real/` next to a `<name>.expected.json`:

```json
{
  "fileName": "metlife_group_cert.pdf",
  "description": "what this doc tests",
  "policyCount": 1,
  "containsSensitive": false,
  "policies": [
    { "_match": {"insuredName": "..."}, "carrier": "MetLife", "type": "Term" }
  ]
}
```

Only assert the fields you care about. `_match` finds the policy in the
response (name/subtype/type/flags); values can be a list to mean "any of".
Numbers pass within 2% (or $1); carrier/subtype match loosely; dates exactly.
The runner picks up every `corpus/*/` directory automatically.
