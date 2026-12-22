import { sendEmailVerification, type User } from "firebase/auth";
import { invokePlaid } from "@/lib/plaidApi";

/**
 * Send the email-verification link. Prefers our branded Resend template
 * (send-verification-email edge function); if that isn't configured yet
 * (no Firebase service account in the vault), falls back to Firebase's
 * built-in plain-text verification email so verification always works.
 */
export async function sendBrandedVerification(user: User): Promise<void> {
  if (!user.email) return;
  try {
    const { data, error } = await invokePlaid("send-verification-email", { email: user.email });
    if (!error && data?.sent) return;
  } catch {
    /* fall through to Firebase default */
  }
  await sendEmailVerification(user);
}
