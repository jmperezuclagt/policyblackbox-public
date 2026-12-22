import { Link } from "react-router-dom";
import { Navbar } from "@/components/landing/Navbar";

export default function Terms() {
  return (
    <div className="min-h-screen bg-background">
      <Navbar />

      <main className="max-w-3xl mx-auto px-4 sm:px-6 lg:px-8 pt-[calc(env(safe-area-inset-top)+6rem)] pb-8">
        <div className="prose prose-sm dark:prose-invert max-w-none">
          <h1 className="font-display text-3xl font-bold mb-2">Terms of Service</h1>
          <p className="text-muted-foreground mb-8">
            Last Updated: January 20, 2026
          </p>

          <section className="mb-8">
            <h2 className="font-display text-xl font-semibold mb-4">1. Acceptance of Terms</h2>
            <p className="text-muted-foreground">
              By accessing and using the Policy Blackbox application ("Service"), you accept and agree to be bound by the terms and provisions of this agreement. If you do not agree to these terms, please do not use the Service.
            </p>
          </section>

          <section className="mb-8">
            <h2 className="font-display text-xl font-semibold mb-4">2. Description of Service</h2>
            <p className="text-muted-foreground">
              Policy Blackbox is a personal insurance portfolio management tool that helps users organize, track, and analyze their life insurance policies. The Service provides document analysis, policy aggregation, and portfolio analytics features.
            </p>
          </section>

          <section className="mb-8">
            <h2 className="font-display text-xl font-semibold mb-4">3. User Responsibilities</h2>
            <p className="text-muted-foreground mb-4">You agree to:</p>
            <ul className="list-disc list-inside text-muted-foreground space-y-2">
              <li>Provide accurate and complete information when creating your account</li>
              <li>Maintain the security of your account credentials</li>
              <li>Notify us immediately of any unauthorized access to your account</li>
              <li>Use the Service only for lawful purposes</li>
              <li>Not upload any content that infringes on third-party rights</li>
            </ul>
          </section>

          <section className="mb-8">
            <h2 className="font-display text-xl font-semibold mb-4">4. Intellectual Property</h2>
            <p className="text-muted-foreground">
              All content, features, and functionality of the Service, including but not limited to text, graphics, logos, and software, are the exclusive property of Policy Blackbox and are protected by international copyright, trademark, and other intellectual property laws.
            </p>
          </section>

          <section className="mb-8">
            <h2 className="font-display text-xl font-semibold mb-4">5. Third-Party Services and Trademarks</h2>
            <p className="text-muted-foreground">
              The Service may display names, logos, or trademarks of insurance companies, employers, or other third parties solely for the purpose of helping users identify their policies. Policy Blackbox is not affiliated with, endorsed by, or sponsored by any insurance company or employer mentioned within the Service. All third-party trademarks are the property of their respective owners.
            </p>
          </section>

          <section className="mb-8">
            <h2 className="font-display text-xl font-semibold mb-4">6. Privacy and Data Protection</h2>
            <p className="text-muted-foreground">
              Your privacy is important to us. Our use of your personal information is governed by our Privacy Policy, which is incorporated into these Terms by reference. By using the Service, you consent to our collection, use, and sharing of information as described in the Privacy Policy.
            </p>
          </section>

          <section className="mb-8">
            <h2 className="font-display text-xl font-semibold mb-4">7. AI-Powered Document Analysis</h2>
            <p className="text-muted-foreground">
              The Service uses artificial intelligence to analyze insurance documents. While we strive for accuracy, AI-extracted information may contain errors. Users are responsible for reviewing and verifying all extracted data before relying on it for any purpose. Policy Blackbox is not liable for any inaccuracies in AI-processed data.
            </p>
          </section>

          <section className="mb-8">
            <h2 className="font-display text-xl font-semibold mb-4">8. Disclaimer of Warranties</h2>
            <p className="text-muted-foreground">
              THE SERVICE IS PROVIDED "AS IS" WITHOUT WARRANTIES OF ANY KIND, EITHER EXPRESS OR IMPLIED. POLICY BLACKBOX DOES NOT PROVIDE INSURANCE, FINANCIAL, TAX, OR LEGAL ADVICE. THE INFORMATION PROVIDED THROUGH THE SERVICE IS FOR INFORMATIONAL PURPOSES ONLY AND SHOULD NOT BE RELIED UPON AS A SUBSTITUTE FOR PROFESSIONAL ADVICE.
            </p>
          </section>

          <section className="mb-8">
            <h2 className="font-display text-xl font-semibold mb-4">9. Limitation of Liability</h2>
            <p className="text-muted-foreground">
              IN NO EVENT SHALL POLICY BLACKBOX BE LIABLE FOR ANY INDIRECT, INCIDENTAL, SPECIAL, CONSEQUENTIAL, OR PUNITIVE DAMAGES ARISING OUT OF OR RELATING TO YOUR USE OF THE SERVICE, WHETHER BASED ON WARRANTY, CONTRACT, TORT, OR ANY OTHER LEGAL THEORY.
            </p>
          </section>

          <section className="mb-8">
            <h2 className="font-display text-xl font-semibold mb-4">10. Pricing</h2>
            <p className="text-muted-foreground">
              Policy Blackbox is currently free to use. Premium features may be introduced in a future update, with clear pricing disclosed at that time before any charges are applied.
            </p>
          </section>

          <section className="mb-8">
            <h2 className="font-display text-xl font-semibold mb-4">11. Termination</h2>
            <p className="text-muted-foreground">
              We reserve the right to terminate or suspend your account and access to the Service at our sole discretion, without notice, for conduct that we believe violates these Terms or is harmful to other users, us, or third parties, or for any other reason.
            </p>
          </section>

          <section className="mb-8">
            <h2 className="font-display text-xl font-semibold mb-4">12. Changes to Terms</h2>
            <p className="text-muted-foreground">
              We reserve the right to modify these Terms at any time. We will notify users of any material changes by posting the new Terms on the Service and updating the "Last Updated" date. Your continued use of the Service after such changes constitutes acceptance of the new Terms.
            </p>
          </section>

          <section className="mb-8">
            <h2 className="font-display text-xl font-semibold mb-4">13. Governing Law</h2>
            <p className="text-muted-foreground">
              These Terms shall be governed by and construed in accordance with the laws of the United States, without regard to its conflict of law provisions.
            </p>
          </section>

          <section className="mb-8">
            <h2 className="font-display text-xl font-semibold mb-4">14. Contact Information</h2>
            <p className="text-muted-foreground">
              If you have any questions about these Terms, please contact us at{" "}
              <Link to="/contact" className="text-primary hover:underline">our contact page</Link>.
            </p>
          </section>
        </div>
      </main>
    </div>
  );
}
