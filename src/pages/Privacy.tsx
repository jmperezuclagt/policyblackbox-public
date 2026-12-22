import { Link } from "react-router-dom";
import { Navbar } from "@/components/landing/Navbar";

export default function Privacy() {
  return (
    <div className="min-h-screen bg-background">
      <Navbar />

      {/* Content */}
      <main className="max-w-3xl mx-auto px-4 pt-[calc(env(safe-area-inset-top)+6rem)] pb-12">
        <h1 className="font-display text-3xl font-bold mb-2">Privacy Policy</h1>
        <p className="text-muted-foreground mb-8">Last updated: July 13, 2026</p>

        <div className="prose prose-neutral dark:prose-invert max-w-none space-y-6">
          <section>
            <h2 className="font-display text-xl font-semibold mb-3">1. Introduction</h2>
            <p className="text-muted-foreground leading-relaxed">
              Policy Blackbox ("we," "our," or "us") is committed to protecting your privacy. This Privacy Policy explains how we collect, use, disclose, and safeguard your information when you use our mobile application and web services.
            </p>
          </section>

          <section>
            <h2 className="font-display text-xl font-semibold mb-3">2. Information We Collect</h2>
            <p className="text-muted-foreground leading-relaxed mb-3">
              We collect information that you provide directly to us, including:
            </p>
            <ul className="list-disc list-inside text-muted-foreground space-y-2">
              <li>Account information (name, email address via Google Sign-In)</li>
              <li>Insurance policy details you choose to enter or upload</li>
              <li>Beneficiary and coverage information</li>
              <li>Documents you upload for policy parsing</li>
            </ul>
            <p className="text-muted-foreground leading-relaxed mt-3">
              If you choose to connect a bank account, we also collect bank account and
              transaction information through Plaid, as described in Section 3a.
            </p>
          </section>

          <section>
            <h2 className="font-display text-xl font-semibold mb-3">3a. Bank Account Data (Plaid)</h2>
            <p className="text-muted-foreground leading-relaxed mb-3">
              You can optionally connect a bank account so we can detect insurance premium
              payments you're already making. This connection is powered by{" "}
              <a href="https://plaid.com" target="_blank" rel="noreferrer" className="text-primary hover:underline">Plaid</a>.
              When you connect a bank:
            </p>
            <ul className="list-disc list-inside text-muted-foreground space-y-2">
              <li>You authenticate directly with your bank — we never see or store your bank username or password</li>
              <li>We receive read-only access to up to 24 months of transaction history, which we scan for recurring insurance payments</li>
              <li>We cannot move money or make any changes to your bank account</li>
              <li>You can disconnect a bank at any time in the app, which revokes our access and deletes the connection</li>
              <li>Your data is also handled according to{" "}
                <a href="https://plaid.com/legal/#end-user-privacy-policy" target="_blank" rel="noreferrer" className="text-primary hover:underline">
                  Plaid's End User Privacy Policy
                </a>
              </li>
            </ul>
          </section>

          <section>
            <h2 className="font-display text-xl font-semibold mb-3">3. How We Use Your Information</h2>
            <p className="text-muted-foreground leading-relaxed mb-3">
              We use the information we collect to:
            </p>
            <ul className="list-disc list-inside text-muted-foreground space-y-2">
              <li>Provide, maintain, and improve our services</li>
              <li>Calculate your Policy Health Score and insights</li>
              <li>Store and organize your insurance portfolio</li>
              <li>Send you technical notices and support messages</li>
              <li>Respond to your comments and questions</li>
            </ul>
          </section>

          <section>
            <h2 className="font-display text-xl font-semibold mb-3">4. Data Security</h2>
            <p className="text-muted-foreground leading-relaxed mb-3">
              We implement strong security measures to protect your information. Specifically:
            </p>
            <ul className="list-disc list-inside text-muted-foreground space-y-2">
              <li>All data is encrypted in transit (TLS) and at rest.</li>
              <li>Uploaded documents are stored in a private, per-user area and are accessible only to you, through authenticated requests — we do not publish public or shareable file links.</li>
              <li>Access is scoped by security rules so that one account can never read another account's documents or data.</li>
              <li>You can enable Face ID / Touch ID / passcode app lock, and two-factor authentication is available on your sign-in.</li>
              <li>Our infrastructure runs on providers that maintain SOC 2 Type II attestations (see Subprocessors below).</li>
            </ul>
          </section>

          <section>
            <h2 className="font-display text-xl font-semibold mb-3">4a. Sensitive Identifiers (SSN / EIN)</h2>
            <p className="text-muted-foreground leading-relaxed mb-3">
              We deliberately minimize handling of highly sensitive identifiers. We do not want, need, or keep your Social Security Number (SSN), Employer Identification Number (EIN), or Tax ID:
            </p>
            <ul className="list-disc list-inside text-muted-foreground space-y-2">
              <li>Extracted policy data is scrubbed of any SSN/EIN/Tax ID before it is saved, and these numbers are never displayed anywhere in the app.</li>
              <li>If a document you upload appears to contain an SSN/EIN, we use it only transiently to read the coverage details and then <span className="font-medium">discard the original file — it is not stored</span>. The scrubbed policy details are kept; the sensitive source document is not.</li>
              <li>These protections are enforced in the document-processing service, on our servers, and in the app.</li>
            </ul>
          </section>

          <section>
            <h2 className="font-display text-xl font-semibold mb-3">5. Data Retention</h2>
            <p className="text-muted-foreground leading-relaxed">
              We retain your personal information for as long as your account is active or as needed to provide you services. You may request deletion of your account and associated data at any time by contacting us.
            </p>
          </section>

          <section>
            <h2 className="font-display text-xl font-semibold mb-3">6. Third-Party Services</h2>
            <p className="text-muted-foreground leading-relaxed">
              We use Google Sign-In and Apple Sign-In for authentication, and Plaid for optional bank connectivity. When you use these services, their respective privacy policies apply to the information they collect. <span className="font-medium">We do not sell your personal information to third parties.</span> The full list of service providers who process data on our behalf is in Section 6a.
            </p>
          </section>

          <section>
            <h2 className="font-display text-xl font-semibold mb-3">6a. Subprocessors</h2>
            <p className="text-muted-foreground leading-relaxed mb-3">
              We rely on a small set of vetted service providers ("subprocessors") to operate Policy Blackbox. Each processes only the data needed for its function, under its own privacy and security commitments; the major providers maintain SOC 2 Type II attestations.
            </p>
            <ul className="list-disc list-inside text-muted-foreground space-y-2">
              <li><span className="font-medium text-foreground">Google Firebase</span> (Google Cloud) — account authentication, database, and encrypted document storage.</li>
              <li><span className="font-medium text-foreground">Supabase</span> — hosts the secure functions that parse your documents and look up group carriers, plus supporting databases.</li>
              <li><span className="font-medium text-foreground">Anthropic (Claude)</span> — reads documents and paystubs you upload to extract coverage details. Content is processed to return results and is <span className="font-medium">not used to train Anthropic's models</span>; we do not retain the document with Anthropic beyond processing.</li>
              <li><span className="font-medium text-foreground">Plaid</span> — optional, read-only bank connectivity to detect insurance premiums (see Section 3a).</li>
              <li><span className="font-medium text-foreground">RevenueCat</span> — manages subscriptions and purchases; receives a pseudonymous user ID and purchase status, not your policy data.</li>
              <li><span className="font-medium text-foreground">Resend</span> — delivers transactional emails (verification, and portfolio copies you explicitly send to a trusted contact); receives the recipient address and message content.</li>
            </ul>
            <p className="text-muted-foreground leading-relaxed mt-3">
              We do not sell or rent your data, and we do not share it with advertisers.
            </p>
          </section>

          <section>
            <h2 className="font-display text-xl font-semibold mb-3">7. Your Rights</h2>
            <p className="text-muted-foreground leading-relaxed mb-3">
              You have the right to:
            </p>
            <ul className="list-disc list-inside text-muted-foreground space-y-2">
              <li>Access the personal information we hold about you</li>
              <li>Request correction of inaccurate data</li>
              <li>Request deletion of your data</li>
              <li>Export your data in a portable format</li>
              <li>Opt out of marketing communications</li>
            </ul>
          </section>

          <section>
            <h2 className="font-display text-xl font-semibold mb-3">8. Children's Privacy</h2>
            <p className="text-muted-foreground leading-relaxed">
              Our services are not intended for children under 18. We do not knowingly collect personal information from children under 18.
            </p>
          </section>

          <section>
            <h2 className="font-display text-xl font-semibold mb-3">9. Changes to This Policy</h2>
            <p className="text-muted-foreground leading-relaxed">
              We may update this Privacy Policy from time to time. We will notify you of any changes by posting the new Privacy Policy on this page and updating the "Last updated" date.
            </p>
          </section>

          <section>
            <h2 className="font-display text-xl font-semibold mb-3">10. Contact Us</h2>
            <p className="text-muted-foreground leading-relaxed">
              If you have questions about this Privacy Policy, please contact us at{" "}
              <Link to="/contact" className="text-primary hover:underline">our contact page</Link>.
            </p>
          </section>
        </div>
      </main>
    </div>
  );
}
