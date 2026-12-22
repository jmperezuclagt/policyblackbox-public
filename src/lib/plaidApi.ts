import { auth } from "@/lib/firebase";
import { supabase } from "@/integrations/supabase/client";

/**
 * Invoke a Plaid edge function with the caller's Firebase ID token attached.
 * The server verifies the token and derives the user from it — identity is
 * never taken from the request body.
 */
export async function invokePlaid<T = any>(
  name: string,
  body: Record<string, unknown> = {},
): Promise<{ data: T | null; error: Error | null }> {
  const user = auth.currentUser;
  if (!user) return { data: null, error: new Error("Not signed in") };
  const token = await user.getIdToken();
  return supabase.functions.invoke(name, {
    body,
    headers: { "x-firebase-token": token },
  });
}
