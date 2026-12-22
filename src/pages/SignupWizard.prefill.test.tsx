import { describe, it, expect, vi, beforeEach } from "vitest";
import { render, screen } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";

// Mock firebase to simulate a user who signed in with Google/Apple and had
// their name captured onto displayName by AuthForm's persistDisplayName.
const currentUser: { displayName: string | null; uid: string } = {
  displayName: "Ada Lovelace",
  uid: "test-uid",
};
vi.mock("@/lib/firebase", () => ({
  auth: { get currentUser() { return currentUser; } },
  db: {},
}));
vi.mock("firebase/firestore", () => ({
  doc: vi.fn(),
  setDoc: vi.fn(),
  serverTimestamp: vi.fn(),
}));
vi.mock("@/hooks/useHousehold", async () => {
  const actual = await vi.importActual<any>("@/hooks/useHousehold");
  return { ...actual, useHousehold: () => ({ saveHousehold: vi.fn() }) };
});
vi.mock("@/hooks/usePolicies", () => ({ usePolicies: () => ({ addPolicy: vi.fn() }) }));

import SignupWizard from "./SignupWizard";

describe("SignupWizard name prefill", () => {
  beforeEach(() => { currentUser.displayName = "Ada Lovelace"; });

  it("prefills the self name field from auth.currentUser.displayName", () => {
    render(<MemoryRouter><SignupWizard /></MemoryRouter>);
    // Welcome screen greets by first name.
    expect(screen.getByText(/Welcome, Ada\./)).toBeInTheDocument();
  });

  it("leaves the greeting generic when no provider name was captured", () => {
    currentUser.displayName = null;
    render(<MemoryRouter><SignupWizard /></MemoryRouter>);
    expect(screen.getByText(/Welcome to Policy Blackbox\./)).toBeInTheDocument();
  });
});
