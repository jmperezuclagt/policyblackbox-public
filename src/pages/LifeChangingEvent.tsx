import { useState, useMemo } from "react";
import { DashboardHeader } from "@/components/dashboard/DashboardHeader";
import { AddPolicyModal } from "@/components/dashboard/AddPolicyModal";
import { ManualAddPolicyModal } from "@/components/dashboard/ManualAddPolicyModal";
import { usePolicies } from "@/hooks/usePolicies";
import { useHousehold } from "@/hooks/useHousehold";
import { getInsuredPersons, getPayers, formatCurrency, naturalDeathPayout } from "@/lib/mockData";
import { 
  AlertTriangle, 
  Phone, 
  Globe, 
  FileText, 
  Clock, 
  Users,
  Heart,
  Shield,
  ChevronDown,
  ChevronUp,
  CheckCircle2,
  Copy,
  Printer
} from "lucide-react";
import jsPDF from "jspdf";
import { brandHeader, brandFooters, exportPdf, PDF_COLORS } from "@/lib/pdfBrand";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import {
  Accordion,
  AccordionContent,
  AccordionItem,
  AccordionTrigger,
} from "@/components/ui/accordion";
import { toast } from "sonner";

// Carrier contact information database
const carrierContacts: Record<string, { phone: string; website: string; claimsUrl?: string; hours?: string }> = {
  "MassMutual": {
    phone: "1-800-272-2216",
    website: "https://www.massmutual.com",
    claimsUrl: "https://www.massmutual.com/claims",
    hours: "Mon-Fri 8AM-8PM ET"
  },
  "American General / Corebridge": {
    phone: "1-800-448-2542",
    website: "https://www.corebridgefinancial.com",
    claimsUrl: "https://www.corebridgefinancial.com/claims",
    hours: "Mon-Fri 8AM-6PM ET"
  },
  "Securian Financial": {
    phone: "1-800-820-4205",
    website: "https://www.securian.com",
    hours: "Mon-Fri 8AM-6PM CT"
  },
  "MetLife": {
    phone: "1-800-638-5433",
    website: "https://www.metlife.com",
    claimsUrl: "https://www.metlife.com/claims",
    hours: "Mon-Fri 8AM-8PM ET"
  },
  "Prudential": {
    phone: "1-800-778-2255",
    website: "https://www.prudential.com",
    hours: "Mon-Fri 8AM-8PM ET"
  },
};

const claimSteps = [
  {
    title: "Gather Required Documents",
    description: "Collect death certificate (certified copies), policy documents, and beneficiary identification.",
    details: [
      "Obtain 10-15 certified copies of the death certificate",
      "Locate all insurance policy documents",
      "Gather beneficiary IDs and Social Security numbers",
      "Collect proof of relationship to deceased (if applicable)"
    ]
  },
  {
    title: "Contact Each Insurance Carrier",
    description: "Call or visit each carrier's website to initiate the claims process.",
    details: [
      "Use the contact information listed below for each policy",
      "Request claim forms or complete online if available",
      "Ask about required documentation specific to that carrier",
      "Note claim numbers and representative names"
    ]
  },
  {
    title: "Complete & Submit Claim Forms",
    description: "Fill out all required paperwork accurately and submit with supporting documents.",
    details: [
      "Complete claim forms for each policy",
      "Attach certified death certificate to each claim",
      "Include beneficiary identification documents",
      "Keep copies of everything submitted"
    ]
  },
  {
    title: "Follow Up & Track Progress",
    description: "Monitor each claim's status and respond promptly to any requests.",
    details: [
      "Follow up weekly if no response within 7-10 days",
      "Respond immediately to requests for additional information",
      "Document all communications with dates and names",
      "Claims typically process within 30-60 days"
    ]
  }
];

export default function LifeChangingEvent() {
  const [isAddPolicyOpen, setIsAddPolicyOpen] = useState(false);
  const [isManualAddOpen, setIsManualAddOpen] = useState(false);
  
  const { policies, addPolicy } = usePolicies();
  const { household, saveHousehold } = useHousehold();
  const insuredPersons = useMemo(() => getInsuredPersons(policies), [policies]);
  const payers = useMemo(() => getPayers(policies), [policies]);
  // Person pickers are fed by the household (source of truth for people).
  const householdNames = useMemo(
    () => household.people.map(p => p.name).filter(Boolean),
    [household.people]
  );
  const pickerPeople = householdNames.length > 0 ? householdNames : insuredPersons;
  const pickerPayers = householdNames.length > 0 ? householdNames : payers;

  // Group policies by carrier for claim filing
  const policiesByCarrier = useMemo(() => {
    const grouped: Record<string, typeof policies> = {};
    policies.forEach(policy => {
      if (!grouped[policy.carrier]) {
        grouped[policy.carrier] = [];
      }
      grouped[policy.carrier].push(policy);
    });
    return grouped;
  }, [policies]);

  // Group policies by insured person
  const policiesByInsured = useMemo(() => {
    const grouped: Record<string, typeof policies> = {};
    policies.forEach(policy => {
      if (!grouped[policy.insuredName]) {
        grouped[policy.insuredName] = [];
      }
      grouped[policy.insuredName].push(policy);
    });
    return grouped;
  }, [policies]);

  const copyToClipboard = (text: string, label: string) => {
    navigator.clipboard.writeText(text);
    toast.success(`${label} copied to clipboard`);
  };

  // Any-cause payout (life only) — AD&D pays solely on accidental death, so it
  // isn't summed into the headline life-coverage figure.
  const getTotalBenefitForInsured = (insuredName: string) => {
    const insuredPolicies = policies.filter(p => p.insuredName === insuredName);
    return insuredPolicies.reduce((sum, p) => sum + naturalDeathPayout(p), 0);
  };

  const generatePDF = async () => {
    const doc = new jsPDF();
    const pageWidth = doc.internal.pageSize.getWidth();
    const pageHeight = doc.internal.pageSize.getHeight();
    const margin = 14;
    let y = brandHeader(
      doc,
      "Emergency Claims Reference",
      `Generated ${new Date().toLocaleDateString("en-US", { year: "numeric", month: "long", day: "numeric" })}`
    );

    // Start a fresh page (with the branded band) whenever a block won't fit.
    const ensureSpace = (needed: number) => {
      if (y + needed > pageHeight - 16) {
        doc.addPage();
        y = brandHeader(doc, "Emergency Claims Reference (continued)");
      }
    };

    const sectionTitle = (label: string) => {
      ensureSpace(14);
      doc.setFontSize(13);
      doc.setFont("helvetica", "bold");
      doc.setTextColor(...PDF_COLORS.dark);
      doc.text(label, margin, y);
      doc.setFillColor(...PDF_COLORS.orange);
      doc.rect(margin, y + 1.5, 24, 0.8, "F");
      y += 9;
    };

    // ── Policies by family member ──
    sectionTitle("Policies by Family Member");

    Object.entries(policiesByInsured).forEach(([insuredName, insuredPolicies]) => {
      ensureSpace(10 + insuredPolicies.length * 12);

      doc.setFontSize(11);
      doc.setFont("helvetica", "bold");
      doc.setTextColor(...PDF_COLORS.text);
      doc.text(insuredName, margin, y);
      doc.setTextColor(...PDF_COLORS.orange);
      doc.text(formatCurrency(getTotalBenefitForInsured(insuredName)), pageWidth - margin, y, { align: "right" });
      y += 6;

      insuredPolicies.forEach((policy) => {
        ensureSpace(12);
        // Light card row per policy
        doc.setFillColor(248, 248, 248);
        doc.roundedRect(margin, y - 3.5, pageWidth - margin * 2, 10.5, 1.5, 1.5, "F");
        doc.setFontSize(9);
        doc.setFont("helvetica", "bold");
        doc.setTextColor(...PDF_COLORS.text);
        doc.text(`${policy.carrier} — ${policy.type}`, margin + 3, y);
        doc.setFont("helvetica", "normal");
        doc.setTextColor(...PDF_COLORS.muted);
        const detail = [
          `Policy #: ${policy.policyNumber || "N/A"}`,
          `Benefit: ${formatCurrency(policy.deathBenefit)}`,
          policy.primaryBeneficiary ? `Beneficiary: ${policy.primaryBeneficiary}` : "Beneficiary: verify with carrier",
        ].join("    ");
        doc.text(detail, margin + 3, y + 4.2);
        y += 12;
      });
      y += 3;
    });

    // ── Carrier contacts ──
    y += 2;
    sectionTitle("Carrier Contacts");

    Object.entries(policiesByCarrier).forEach(([carrier]) => {
      ensureSpace(13);
      const contact = carrierContacts[carrier] || { phone: "N/A", website: "N/A" };
      doc.setFillColor(248, 248, 248);
      doc.roundedRect(margin, y - 3.5, pageWidth - margin * 2, 10.5, 1.5, 1.5, "F");
      doc.setFontSize(9);
      doc.setFont("helvetica", "bold");
      doc.setTextColor(...PDF_COLORS.text);
      doc.text(carrier, margin + 3, y);
      doc.setFont("helvetica", "normal");
      doc.setTextColor(...PDF_COLORS.muted);
      doc.text(
        `Phone: ${contact.phone}    ${contact.website !== "N/A" ? `Web: ${contact.website.replace(/^https?:\/\//, "")}` : ""}`,
        margin + 3, y + 4.2
      );
      y += 12;
    });

    // ── How to file a claim ──
    y += 2;
    sectionTitle("How to File a Claim");
    const claimSteps = [
      "Get 5–10 certified copies of the death certificate from the funeral home or vital records office.",
      "Call each carrier's claims line (numbers above) and request claim forms for every policy.",
      "Submit forms with a certified death certificate — claims typically pay out within 30–60 days.",
      "Follow up weekly and document every call with dates and names.",
    ];
    claimSteps.forEach((step, i) => {
      ensureSpace(9);
      doc.setFontSize(9);
      doc.setFont("helvetica", "bold");
      doc.setTextColor(...PDF_COLORS.orange);
      doc.text(`${i + 1}.`, margin, y);
      doc.setFont("helvetica", "normal");
      doc.setTextColor(...PDF_COLORS.text);
      const lines = doc.splitTextToSize(step, pageWidth - margin * 2 - 8);
      doc.text(lines, margin + 6, y);
      y += lines.length * 4.2 + 2.5;
    });

    brandFooters(doc);

    try {
      await exportPdf(doc, "Policy-Blackbox-Emergency-Reference.pdf");
      toast.success("PDF ready");
    } catch (err) {
      // User dismissing the share sheet throws — that's not an error.
      if (err instanceof Error && !/cancel/i.test(err.message)) {
        toast.error("Couldn't export the PDF. Please try again.");
      }
    }
  };

  return (
    <div className="min-h-screen">
      <DashboardHeader
        onAddPolicy={() => setIsAddPolicyOpen(true)}
        onManualAdd={() => setIsManualAddOpen(true)}
      />

      <main className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        {/* Page Header */}
        <div className="mb-8">
          <div className="flex items-center gap-3 mb-4">
            <div className="w-12 h-12 rounded-xl bg-destructive/10 flex items-center justify-center">
              <Heart className="w-6 h-6 text-destructive" />
            </div>
            <div>
              <h1 className="font-display text-3xl font-bold">Life Changing Event Guide</h1>
              <p className="text-muted-foreground">What to do in an emergency - claim filing resources and contacts</p>
            </div>
          </div>
        </div>

        {/* Quick Action Banner */}
        <Card className="mb-8 border-destructive/20 bg-destructive/5">
          <CardContent className="pt-6">
            <div className="flex items-start gap-4">
              <AlertTriangle className="w-6 h-6 text-destructive flex-shrink-0 mt-1" />
              <div>
                <h3 className="font-semibold text-lg mb-2">In Case of Emergency</h3>
                <p className="text-muted-foreground mb-4">
                  If you need to file a claim, follow the step-by-step process below. All your policy numbers and carrier contacts are listed for easy reference.
                </p>
                <div className="flex flex-wrap gap-3 items-center">
                  <Badge variant="outline" className="text-sm">
                    <Shield className="w-3 h-3 mr-1" />
                    {policies.length} Active Policies
                  </Badge>
                  <Badge variant="outline" className="text-sm">
                    <Users className="w-3 h-3 mr-1" />
                    {Object.keys(policiesByInsured).length} Insured Family Members
                  </Badge>
                  <Button variant="gold" size="sm" onClick={generatePDF}>
                    <Printer className="w-4 h-4 mr-2" />
                    Print All Documents
                  </Button>
                </div>
              </div>
            </div>
          </CardContent>
        </Card>

        {/* Claim Filing Process */}
        <div className="mb-8">
          <h2 className="font-display text-xl font-semibold mb-4 flex items-center gap-2">
            <Clock className="w-5 h-5 text-primary" />
            Claim Filing Process
          </h2>
          <div className="grid gap-4">
            {claimSteps.map((step, index) => (
              <Card key={index}>
                <CardHeader className="pb-2">
                  <div className="flex items-start gap-4">
                    <div className="w-8 h-8 rounded-full bg-primary text-primary-foreground flex items-center justify-center font-bold text-sm flex-shrink-0">
                      {index + 1}
                    </div>
                    <div>
                      <CardTitle className="text-lg">{step.title}</CardTitle>
                      <CardDescription>{step.description}</CardDescription>
                    </div>
                  </div>
                </CardHeader>
                <CardContent className="pl-16">
                  <ul className="space-y-2">
                    {step.details.map((detail, i) => (
                      <li key={i} className="flex items-start gap-2 text-sm text-muted-foreground">
                        <CheckCircle2 className="w-4 h-4 text-primary flex-shrink-0 mt-0.5" />
                        {detail}
                      </li>
                    ))}
                  </ul>
                </CardContent>
              </Card>
            ))}
          </div>
        </div>

        {/* Policies by Insured Person */}
        <div className="mb-8">
          <h2 className="font-display text-xl font-semibold mb-4 flex items-center gap-2">
            <Users className="w-5 h-5 text-primary" />
            Policies by Family Member
          </h2>
          <Accordion type="single" collapsible className="space-y-2">
            {Object.entries(policiesByInsured).map(([insuredName, insuredPolicies]) => (
              <AccordionItem key={insuredName} value={insuredName} className="border rounded-lg px-4">
                <AccordionTrigger className="hover:no-underline">
                  <div className="flex items-center justify-between w-full pr-4">
                    <div className="flex items-center gap-3">
                      <div className="w-10 h-10 rounded-full bg-primary/10 flex items-center justify-center">
                        <Users className="w-5 h-5 text-primary" />
                      </div>
                      <div className="text-left">
                        <p className="font-semibold">{insuredName}</p>
                        <p className="text-sm text-muted-foreground">{insuredPolicies.length} policies</p>
                      </div>
                    </div>
                    <Badge variant="secondary" className="mr-4">
                      {formatCurrency(getTotalBenefitForInsured(insuredName))} Life Coverage
                    </Badge>
                  </div>
                </AccordionTrigger>
                <AccordionContent>
                  <div className="space-y-3 pt-2 pb-4">
                    {insuredPolicies.map((policy) => (
                      <div key={policy.id} className="bg-muted/50 rounded-lg p-4">
                        <div className="flex items-start justify-between mb-2">
                          <div>
                            <p className="font-medium">{policy.carrier}</p>
                            <p className="text-sm text-muted-foreground">{policy.type} • {policy.source}</p>
                          </div>
                          <Badge variant="outline">{formatCurrency(policy.deathBenefit)}</Badge>
                        </div>
                        {policy.policyNumber && (
                          <div className="flex items-center gap-2 mt-2">
                            <span className="text-sm text-muted-foreground">Policy #:</span>
                            <code className="text-sm bg-background px-2 py-0.5 rounded">{policy.policyNumber}</code>
                            <Button
                              variant="ghost"
                              size="icon"
                              className="h-6 w-6"
                              onClick={() => copyToClipboard(policy.policyNumber || "", "Policy number")}
                            >
                              <Copy className="w-3 h-3" />
                            </Button>
                          </div>
                        )}
                      </div>
                    ))}
                  </div>
                </AccordionContent>
              </AccordionItem>
            ))}
          </Accordion>
        </div>

        {/* Carrier Contact Information */}
        <div className="mb-8">
          <h2 className="font-display text-xl font-semibold mb-4 flex items-center gap-2">
            <Phone className="w-5 h-5 text-primary" />
            Carrier Contact Information
          </h2>
          <div className="grid gap-4">
            {Object.entries(policiesByCarrier).map(([carrier, carrierPolicies]) => {
              const contact = carrierContacts[carrier] || { phone: "N/A", website: "N/A" };
              const totalBenefit = carrierPolicies.reduce((sum, p) => sum + p.deathBenefit, 0);
              
              return (
                <Card key={carrier}>
                  <CardContent className="pt-6">
                    <div className="flex flex-col lg:flex-row lg:items-start lg:justify-between gap-4">
                      <div className="flex-1">
                        <h3 className="font-semibold text-lg mb-1">{carrier}</h3>
                        <p className="text-sm text-muted-foreground mb-3">
                          {carrierPolicies.length} {carrierPolicies.length === 1 ? 'policy' : 'policies'} • {formatCurrency(totalBenefit)} total coverage
                        </p>
                        
                        {/* Policy Numbers */}
                        <div className="flex flex-wrap gap-2 mb-4">
                          {carrierPolicies.map((policy) => (
                            <div key={policy.id} className="flex items-center gap-1 bg-muted rounded px-2 py-1">
                              <span className="text-xs text-muted-foreground">{policy.insuredName}:</span>
                              <code className="text-xs">{policy.policyNumber || "No number"}</code>
                              {policy.policyNumber && (
                                <Button
                                  variant="ghost"
                                  size="icon"
                                  className="h-5 w-5"
                                  onClick={() => copyToClipboard(policy.policyNumber || "", "Policy number")}
                                >
                                  <Copy className="w-2.5 h-2.5" />
                                </Button>
                              )}
                            </div>
                          ))}
                        </div>
                      </div>
                      
                      {/* Contact Info */}
                      <div className="flex flex-col gap-2 lg:items-end">
                        <Button
                          variant="outline"
                          className="justify-start lg:justify-end"
                          onClick={() => copyToClipboard(contact.phone, "Phone number")}
                        >
                          <Phone className="w-4 h-4 mr-2" />
                          {contact.phone}
                        </Button>
                        <Button
                          variant="outline"
                          className="justify-start lg:justify-end"
                          asChild
                        >
                          <a href={contact.website} target="_blank" rel="noopener noreferrer">
                            <Globe className="w-4 h-4 mr-2" />
                            Visit Website
                          </a>
                        </Button>
                        {contact.claimsUrl && (
                          <Button
                            variant="gold"
                            className="justify-start lg:justify-end"
                            asChild
                          >
                            <a href={contact.claimsUrl} target="_blank" rel="noopener noreferrer">
                              <FileText className="w-4 h-4 mr-2" />
                              File Claim Online
                            </a>
                          </Button>
                        )}
                        {contact.hours && (
                          <p className="text-xs text-muted-foreground flex items-center gap-1">
                            <Clock className="w-3 h-3" />
                            {contact.hours}
                          </p>
                        )}
                      </div>
                    </div>
                  </CardContent>
                </Card>
              );
            })}
          </div>
        </div>

        {/* Processing Timeline */}
        <Card>
          <CardHeader>
            <CardTitle className="flex items-center gap-2">
              <Clock className="w-5 h-5 text-primary" />
              What to Expect - Processing Timeline
            </CardTitle>
          </CardHeader>
          <CardContent>
            <div className="grid sm:grid-cols-3 gap-4">
              <div className="text-center p-4 bg-muted/50 rounded-lg">
                <p className="text-2xl font-bold text-primary">24-48 hrs</p>
                <p className="text-sm text-muted-foreground">Claim acknowledgment</p>
              </div>
              <div className="text-center p-4 bg-muted/50 rounded-lg">
                <p className="text-2xl font-bold text-primary">7-14 days</p>
                <p className="text-sm text-muted-foreground">Initial review period</p>
              </div>
              <div className="text-center p-4 bg-muted/50 rounded-lg">
                <p className="text-2xl font-bold text-primary">30-60 days</p>
                <p className="text-sm text-muted-foreground">Typical payout timeline</p>
              </div>
            </div>
          </CardContent>
        </Card>
      </main>

      <AddPolicyModal
        open={isAddPolicyOpen}
        onOpenChange={setIsAddPolicyOpen}
        onPolicyAdded={addPolicy}
        existingPolicies={policies}
        onManualAdd={() => setIsManualAddOpen(true)}
        household={household.people}
        onHouseholdChange={(people) => saveHousehold(people, true)}
      />

      <ManualAddPolicyModal
        open={isManualAddOpen}
        onOpenChange={setIsManualAddOpen}
        onPolicyAdded={addPolicy}
        insuredPersons={pickerPeople}
        payers={pickerPayers}
      />
    </div>
  );
}