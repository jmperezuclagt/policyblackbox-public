import { describe, expect, it } from "vitest";
import {
  classifyCoverageKnowledge,
  classifyFromResolverRow,
} from "./coverageConfidence";

describe("classifyCoverageKnowledge", () => {
  it("returns tier 6 with no employer", () => {
    const k = classifyCoverageKnowledge({ employerMatched: false, coverageExists: false });
    expect(k.tier).toBe(6);
  });

  it("returns tier 5 when employer matched but no coverage", () => {
    const k = classifyCoverageKnowledge({ employerMatched: true, coverageExists: false });
    expect(k.tier).toBe(5);
  });

  it("returns tier 4 when coverage exists without types", () => {
    const k = classifyCoverageKnowledge({
      employerMatched: true,
      coverageExists: true,
    });
    expect(k.tier).toBe(4);
  });

  it("returns tier 3 for types without amounts", () => {
    const k = classifyCoverageKnowledge({
      employerMatched: true,
      coverageExists: true,
      coversBasicLife: true,
    });
    expect(k.tier).toBe(3);
    expect(k.hasAmounts).toBe(false);
  });

  it("job posting alone without hasAmount lands at tier 3", () => {
    const k = classifyCoverageKnowledge({
      employerMatched: true,
      coverageExists: false,
      jobPostingLife: true,
    });
    expect(k.tier).toBe(3);
    expect(k.hasAmounts).toBe(false);
    expect(k.coversBasicLife).toBe(true);
  });

  it("never uses jobPosting* flags as dollar evidence (caller must omit hasAmount)", () => {
    const k = classifyCoverageKnowledge({
      employerMatched: true,
      coverageExists: false,
      jobPostingLife: true,
      jobPostingAdd: true,
      // Intentional: scrapers must not pass hasAmount for job boards.
      hasAmount: false,
    });
    expect(k.hasAmounts).toBe(false);
    expect(k.tier).toBe(3);
  });

  it("returns tier 1 when amount + types known", () => {
    const k = classifyCoverageKnowledge({
      employerMatched: true,
      coverageExists: true,
      coversBasicLife: true,
      coversBasicAdd: true,
      hasAmount: true,
    });
    expect(k.tier).toBe(1);
  });
});

describe("classifyFromResolverRow", () => {
  it("treats formula + life text as coverage with types", () => {
    const k = classifyFromResolverRow(
      {
        carrier_name: "MetLife",
        resolved_life: "1x salary",
        resolved_source: "formula",
      },
      { employerMatched: true, needsSalaryToSize: true },
    );
    expect(k.tier).toBeGreaterThanOrEqual(3);
    expect(k.needsSalaryToSize).toBe(true);
    expect(k.hasAmounts).toBe(false);
  });

  it("does not treat reported unverified as sized amount without opts.amount", () => {
    const k = classifyFromResolverRow(
      {
        resolved_life: "reported, unverified: $50,000 flat",
        resolved_source: "web_v2",
      },
      { employerMatched: true },
    );
    expect(k.hasAmounts).toBe(false);
  });
});
