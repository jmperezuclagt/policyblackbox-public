# Policy Blackbox — Information Security Policy

**Owner:** Founder (sole operator)
**Adopted:** July 9, 2026
**Review cadence:** Annually, or after any security incident or material change to the architecture.

## 1. Scope

This policy covers all systems that store or process Policy Blackbox user data: the
iOS/web application, Supabase (database and edge functions), Firebase Authentication,
Plaid, and the development environment.

## 2. Data handled and minimization

- **Financial data:** Plaid access tokens and transaction data used to detect
  insurance premium payments. Access is read-only; Policy Blackbox cannot move money.
- **Account data:** email address and authentication identifiers via Firebase Auth.
- **Policy data:** insurance policy details users enter or upload.

We collect only what the product needs. Transaction analysis is limited to a
24-month window. Users can disconnect a bank at any time.

## 3. Access control

- Production access (Supabase, Plaid, Firebase, Apple, GitHub) is limited to the
  founder, protected by unique passwords and multi-factor authentication where the
  provider supports it.
- Database access from clients is gated by row-level security; Plaid access tokens
  are only readable by server-side functions using the service role, never by
  client applications.
- API secrets (Plaid, service keys) live in the Supabase secrets vault, never in
  source control or client code.

## 4. Encryption

- All data in transit uses TLS 1.2+ (between clients and Supabase/Firebase/Plaid).
- Data at rest is encrypted by the managed providers (Supabase/Postgres, Firebase).

## 5. Vendor management

Core vendors — Plaid, Supabase, Firebase/Google, Apple — are SOC 2–audited managed
platforms. New vendors handling user data require a review of their security
posture before adoption.

## 6. Secure development

- Code is version-controlled on GitHub; changes to production paths are reviewed
  (including AI-assisted review) before deploy.
- Dependencies are kept current; security advisories for the stack are monitored
  via automated dependency scanning (GitHub Dependabot) on every commit.
- Identified vulnerabilities are patched within a defined SLA: critical within
  7 days, high within 30 days, others within 90 days.
- End-of-life software is monitored and addressed: runtimes, frameworks, and
  dependencies are upgraded before or promptly after they leave vendor support.
- Secrets found to be exposed (e.g., pasted into logs or chat) are rotated promptly.

## 7. Risk identification and monitoring

- Supabase and Plaid dashboard logs are the primary monitoring surfaces; anomalies
  in function errors or Link sessions are investigated as they appear.
- An informal risk review (what data we hold, who can reach it, what changed)
  happens with each significant feature addition, and at least annually.

## 8. Incident response

On suspected compromise, in order:

1. Revoke/rotate affected credentials (Plaid keys, Supabase keys, service tokens).
2. Disable affected functions or endpoints to contain the issue.
3. Assess what data was exposed and for which users.
4. Notify affected users and relevant parties (including Plaid if Plaid data or
   keys are involved) without undue delay.
5. Write down what happened and what was changed to prevent recurrence.

## 9. Data retention and deletion

- Disconnecting a bank stops further transaction access; associated access tokens
  are removed on request.
- Users may request account deletion, which removes their policy data, bank
  connections, and authentication records.

## 10. Device security

Development machines use full-disk encryption (FileVault), OS auto-updates, and
screen lock.
