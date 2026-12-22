import { useState, useEffect } from "react";
import { Link, useNavigate } from "react-router-dom";
import { Logo } from "@/components/Logo";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Switch } from "@/components/ui/switch";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
} from "@/components/ui/alert-dialog";
import { useTheme } from "@/hooks/useTheme";
import { usePremium } from "@/hooks/usePremium";
import { useToast } from "@/hooks/use-toast";
import { useHousehold } from "@/hooks/useHousehold";
import { HouseholdModal } from "@/components/onboarding/HouseholdModal";
import { auth, db, storage } from "@/lib/firebase";
import { signOut, deleteUser, updateProfile, sendPasswordResetEmail, sendEmailVerification } from "firebase/auth";
import { collection, getDocs, deleteDoc, doc, getDoc, setDoc } from "firebase/firestore";
import { ref as storageRef, listAll, deleteObject } from "firebase/storage";
import { ArrowLeft, User, Settings as SettingsIcon, Shield, Moon, Sun, Bell, LogOut, Trash2, Loader2, Users, Pencil, RotateCcw, Landmark, Send, Volume2 } from "lucide-react";
import { soundsMuted, setSoundsMuted, playSound } from "@/lib/sound";
import { usePolicies } from "@/hooks/usePolicies";
import { invokePlaid } from "@/lib/plaidApi";
import { buildPortfolioPdfBase64 } from "@/lib/portfolioPdf";
import { sendBrandedVerification } from "@/lib/verifyEmail";

export default function Settings() {
  const { theme, setTheme } = useTheme();
  const navigate = useNavigate();
  const { toast } = useToast();
  const [showDeleteDialog, setShowDeleteDialog] = useState(false);
  const [showResetDialog, setShowResetDialog] = useState(false);
  const [isDeletingAccount, setIsDeletingAccount] = useState(false);
  const [showHousehold, setShowHousehold] = useState(false);
  const { household, saveHousehold } = useHousehold();
  const { policies } = usePolicies();
  const { unlocked: isPremium } = usePremium();
  const user = auth.currentUser;

  const handleSendToExecutor = async () => {
    if (!profile.executorEmail || policies.length === 0) return;
    setSendingExecutor(true);
    try {
      // Save the executor first so the contact persists.
      const u = auth.currentUser;
      if (u) await setDoc(doc(db, "users", u.uid, "profile", "settings"),
        { executorName: profile.executorName, executorEmail: profile.executorEmail }, { merge: true });
      const content = await buildPortfolioPdfBase64(policies, household.people);
      const { data, error } = await invokePlaid("send-email", {
        template: "executor-portfolio",
        to: profile.executorEmail,
        data: { ownerName: profile.fullName || "A Policy Blackbox user" },
        attachment: { filename: "Policy-Blackbox-Portfolio.pdf", content },
      });
      if (error) throw new Error(error.message);
      if (data?.sent === false && data?.reason === "domain_unverified") {
        toast({
          title: "Almost ready to send",
          description: "Official email delivery is being set up (final domain verification pending). Once it's live, your executor gets the branded email with the PDF automatically.",
        });
        return;
      }
      toast({ title: "Sent to your executor", description: `An official copy of your portfolio (PDF attached) is on its way to ${profile.executorEmail} from Policy Blackbox.` });
    } catch (err: any) {
      const pending = /verify a domain|testing emails|not_configured/i.test(err.message || "");
      toast({
        title: "Couldn't send yet",
        description: pending
          ? "Official sending is being set up (domain verification pending). Your executor will receive the branded email with the PDF once it's live — usually within a day."
          : (err.message || "Please try again."),
        variant: "destructive",
      });
    } finally {
      setSendingExecutor(false);
    }
  };

  // Recursively delete everything under a Storage folder (uploaded documents).
  const deleteStorageFolder = async (path: string): Promise<void> => {
    const { items, prefixes } = await listAll(storageRef(storage, path));
    await Promise.all([
      ...items.map(i => deleteObject(i).catch(() => { /* already gone */ })),
      ...prefixes.map(p => deleteStorageFolder(p.fullPath)),
    ]);
  };

  const handleDeleteAccount = async () => {
    setIsDeletingAccount(true);
    try {
      const user = auth.currentUser;
      if (!user) throw new Error("Not authenticated");

      // 1. Server-side purge FIRST, while still authenticated: revokes bank
      //    access at Plaid and deletes analysis rows. Abort the whole deletion
      //    if it fails — bank access must never outlive the account.
      const { error: purgeError } = await invokePlaid("delete-account", {});
      if (purgeError) {
        throw new Error("Couldn't clear connected services — check your connection and try again.");
      }

      // 2. Uploaded documents in Storage.
      await deleteStorageFolder(`users/${user.uid}`).catch(() => { /* none uploaded */ });

      // 3. Firestore: policies plus every profile doc.
      const snap = await getDocs(collection(db, "users", user.uid, "policies"));
      await Promise.all(snap.docs.map(d => deleteDoc(d.ref)));
      await Promise.all(
        ["settings", "guidedSetup", "ageVerification", "entitlements", "household"]
          .map(id => deleteDoc(doc(db, "users", user.uid, "profile", id)).catch(() => { /* never written */ })),
      );
      await deleteDoc(doc(db, "users", user.uid)).catch(() => { /* no root doc */ });

      // 4. The Auth account last — after this, rules block any further access.
      await deleteUser(user);

      toast({ title: "Account deleted", description: "Your account and all data have been permanently deleted." });
      navigate("/");
    } catch (error) {
      // Firebase requires a recent sign-in before destructive auth operations.
      if ((error as any)?.code === "auth/requires-recent-login") {
        toast({
          title: "Please sign in again first",
          description: "For your security, deleting an account requires a recent sign-in. Sign out, sign back in, then delete.",
          variant: "destructive",
        });
      } else {
        toast({
          title: "Delete failed",
          description: error instanceof Error ? error.message : "An unexpected error occurred.",
          variant: "destructive",
        });
      }
    } finally {
      setIsDeletingAccount(false);
      setShowDeleteDialog(false);
    }
  };

  const handleResetOnboarding = async () => {
    try {
      await saveHousehold([], false);
      localStorage.removeItem("pbb_onboarding_complete");
      toast({ title: "Experience reset", description: "Heading to your fresh start…" });
      navigate("/dashboard");
    } catch {
      toast({ title: "Reset failed", description: "Please try again.", variant: "destructive" });
    } finally {
      setShowResetDialog(false);
    }
  };

  const handleLogout = async () => {
    try {
      await signOut(auth);
      navigate("/login");
    } catch (err: any) {
      toast({ title: "Error signing out", description: err.message, variant: "destructive" });
    }
  };
  // Notification preferences — persisted locally so they survive restarts.
  const [notifications, setNotifications] = useState(() => {
    try {
      const stored = localStorage.getItem("pbb_notification_prefs");
      if (stored) return JSON.parse(stored);
    } catch { /* fall through to defaults */ }
    return {
      policyReminders: true,
      expirationAlerts: true,
      premiumDue: true,
      healthScoreUpdates: false,
      marketingEmails: false,
    };
  });

  // Subtle UI sound effects (on by default). Persisted via the sound module.
  const [soundOn, setSoundOn] = useState(() => !soundsMuted());

  // Profile form state — seeded from the signed-in account, extended fields from Firestore.
  const [profile, setProfile] = useState({
    fullName: "",
    email: "",
    phone: "",
    maritalStatus: "single",
    children: "0",
    property: "none",
    executorName: "",
    executorEmail: "",
  });
  const [isSavingProfile, setIsSavingProfile] = useState(false);
  const [sendingExecutor, setSendingExecutor] = useState(false);

  useEffect(() => {
    const user = auth.currentUser;
    if (!user) return;
    setProfile(prev => ({
      ...prev,
      fullName: user.displayName || prev.fullName,
      email: user.email || prev.email,
    }));
    // Load extended profile fields saved previously
    getDoc(doc(db, "users", user.uid, "profile", "settings"))
      .then(snap => {
        if (snap.exists()) {
          const d = snap.data();
          setProfile(prev => ({
            ...prev,
            fullName: d.fullName || prev.fullName,
            phone: d.phone || "",
            maritalStatus: d.maritalStatus || prev.maritalStatus,
            children: d.children || prev.children,
            property: d.property || prev.property,
            executorName: d.executorName || "",
            executorEmail: d.executorEmail || "",
          }));
        }
      })
      .catch(() => { /* first visit — nothing saved yet */ });
  }, []);

  const handleProfileChange = (field: string, value: string) => {
    setProfile(prev => ({ ...prev, [field]: value }));
  };

  // Apple's "Hide My Email" gives an @privaterelay.appleid.com address — the real
  // email is hidden by design, so show the sign-in method instead of the relay.
  const providerId = auth.currentUser?.providerData[0]?.providerId ?? "";
  const signInMethod = providerId.includes("apple") ? "Apple" : providerId.includes("google") ? "Google" : null;
  const isRelayEmail = profile.email.toLowerCase().endsWith("@privaterelay.appleid.com");
  const emailDisplay = isRelayEmail ? `Signed in with ${signInMethod ?? "Apple"}` : profile.email;

  const handleSaveProfile = async () => {
    const user = auth.currentUser;
    if (!user) return;
    setIsSavingProfile(true);
    try {
      const { email: _email, ...toStore } = profile;
      await setDoc(doc(db, "users", user.uid, "profile", "settings"), toStore, { merge: true });
      if (profile.fullName && profile.fullName !== user.displayName) {
        await updateProfile(user, { displayName: profile.fullName });
      }
      toast({ title: "Profile saved", description: "Your changes have been saved." });
    } catch (err) {
      toast({ title: "Save failed", description: "Couldn't save your profile. Please try again.", variant: "destructive" });
    } finally {
      setIsSavingProfile(false);
    }
  };

  const handleChangePassword = async () => {
    const user = auth.currentUser;
    if (!user?.email) return;
    const hasPassword = user.providerData.some(p => p.providerId === "password");
    if (!hasPassword) {
      const provider = user.providerData[0]?.providerId?.includes("google") ? "Google" : "Apple";
      toast({
        title: `Signed in with ${provider}`,
        description: `Your account uses ${provider} Sign-In — manage your password in your ${provider} account.`,
      });
      return;
    }
    try {
      await sendPasswordResetEmail(auth, user.email);
      toast({ title: "Reset email sent", description: `We sent a password reset link to ${user.email}.` });
    } catch {
      toast({ title: "Couldn't send reset email", description: "Please try again later.", variant: "destructive" });
    }
  };

  const handleNotificationChange = (field: string, value: boolean) => {
    setNotifications(prev => {
      const next = { ...prev, [field]: value };
      try { localStorage.setItem("pbb_notification_prefs", JSON.stringify(next)); } catch { /* ignore */ }
      return next;
    });
  };

  return (
    <div className="min-h-screen bg-background">
      {/* Header */}
      <header className="border-b border-border bg-background/80 backdrop-blur-xl sticky top-0 z-40 pt-[env(safe-area-inset-top)]">
        <div className="max-w-3xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="flex items-center justify-between h-16">
            <div className="flex items-center gap-3">
              <Link to="/dashboard">
                <Button variant="ghost" size="icon">
                  <ArrowLeft className="w-5 h-5" />
                </Button>
              </Link>
              <h1 className="font-display font-bold text-lg">Settings</h1>
            </div>
            <Link to="/" className="flex items-center gap-2">
              <Logo className="h-6 w-6 text-primary" />
              <span className="font-display font-semibold text-sm hidden sm:inline">Policy Blackbox</span>
            </Link>
          </div>
        </div>
      </header>

      <main className="max-w-3xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        <div>
          <div className="text-xs font-semibold tracking-[0.14em] text-accent mb-1.5">ACCOUNT</div>
          <h1 className="font-display text-3xl sm:text-4xl font-bold tracking-tight mb-1">Your Blackbox, your rules.</h1>
          <p className="text-muted-foreground">Profile, household, security, and plan.</p>
        </div>
        <div className="mb-6" />
        <Tabs defaultValue="profile" className="space-y-6">
          <TabsList className="grid w-full grid-cols-2 lg:w-auto lg:inline-grid">
            <TabsTrigger value="profile" className="gap-2">
              <User className="w-4 h-4" />
              Profile
            </TabsTrigger>
            <TabsTrigger value="settings" className="gap-2">
              <SettingsIcon className="w-4 h-4" />
              App Settings
            </TabsTrigger>
          </TabsList>

          {/* Profile Tab */}
          <TabsContent value="profile" className="space-y-6">
            <div className="glass-card p-6 space-y-6">
              <div className="flex items-center gap-4 pb-4 border-b border-border">
                <div className="w-16 h-16 rounded-full bg-gradient-gold flex items-center justify-center text-xl font-bold text-primary-foreground">
                  {(profile.fullName || profile.email || "?").split(' ').map(n => n[0]).join('').slice(0, 2).toUpperCase()}
                </div>
                <div>
                  <div className="flex items-center gap-2">
                    <h2 className="font-display font-semibold text-lg">{profile.fullName || "Your Profile"}</h2>
                    <span className={isPremium
                      ? "text-[11px] font-semibold uppercase tracking-wide px-2 py-0.5 rounded-full bg-primary/15 text-primary border border-primary/30"
                      : "text-[11px] font-semibold uppercase tracking-wide px-2 py-0.5 rounded-full bg-muted text-muted-foreground border border-border"}>
                      {isPremium ? "Premium" : "Free"}
                    </span>
                  </div>
                  <p className="text-sm text-muted-foreground">{emailDisplay}</p>
                  <p className="text-xs text-muted-foreground mt-0.5">
                    {isPremium
                      ? "PolicyBlackbox Premium — all features unlocked"
                      : "Free plan — upgrade for Health Score, Insights & unlimited documents"}
                  </p>
                  {user?.providerData.some(p => p.providerId === "password") && !user.emailVerified && (
                    <p className="text-xs text-warning mt-1">
                      Email not verified —{" "}
                      <button
                        className="underline"
                        onClick={async () => {
                          try {
                            await sendBrandedVerification(user);
                            toast({ title: "Verification email sent", description: `Check ${user.email}.` });
                          } catch {
                            toast({ title: "Couldn't send email", description: "Please try again in a minute.", variant: "destructive" });
                          }
                        }}
                      >
                        resend link
                      </button>
                    </p>
                  )}
                </div>
              </div>

              <div className="grid gap-4 sm:grid-cols-2">
                <div className="space-y-2">
                  <Label htmlFor="fullName">Full Name</Label>
                  <Input
                    id="fullName"
                    value={profile.fullName}
                    onChange={(e) => handleProfileChange('fullName', e.target.value)}
                  />
                </div>

                <div className="space-y-2">
                  <Label htmlFor="email">{isRelayEmail ? "Sign-In" : "Email Address"}</Label>
                  <Input
                    id="email"
                    type={isRelayEmail ? "text" : "email"}
                    value={emailDisplay}
                    disabled
                    className="opacity-70"
                  />
                  <p className="text-xs text-muted-foreground">
                    {isRelayEmail
                      ? "You used Apple's Hide My Email — your real address stays private."
                      : "Your sign-in email can't be changed here."}
                  </p>
                </div>

                <div className="space-y-2">
                  <Label htmlFor="phone">Phone Number</Label>
                  <Input
                    id="phone"
                    type="tel"
                    value={profile.phone}
                    onChange={(e) => handleProfileChange('phone', e.target.value)}
                  />
                </div>

                <div className="space-y-2">
                  <Label htmlFor="maritalStatus">Marital Status</Label>
                  <Select
                    value={profile.maritalStatus}
                    onValueChange={(value) => handleProfileChange('maritalStatus', value)}
                  >
                    <SelectTrigger id="maritalStatus">
                      <SelectValue />
                    </SelectTrigger>
                    <SelectContent>
                      <SelectItem value="single">Single</SelectItem>
                      <SelectItem value="married">Married</SelectItem>
                      <SelectItem value="divorced">Divorced</SelectItem>
                      <SelectItem value="widowed">Widowed</SelectItem>
                      <SelectItem value="domestic-partner">Domestic Partner</SelectItem>
                    </SelectContent>
                  </Select>
                </div>

                <div className="space-y-2">
                  <Label htmlFor="children">Number of Children</Label>
                  <Select
                    value={profile.children}
                    onValueChange={(value) => handleProfileChange('children', value)}
                  >
                    <SelectTrigger id="children">
                      <SelectValue />
                    </SelectTrigger>
                    <SelectContent>
                      <SelectItem value="0">0</SelectItem>
                      <SelectItem value="1">1</SelectItem>
                      <SelectItem value="2">2</SelectItem>
                      <SelectItem value="3">3</SelectItem>
                      <SelectItem value="4">4</SelectItem>
                      <SelectItem value="5+">5+</SelectItem>
                    </SelectContent>
                  </Select>
                </div>

                <div className="space-y-2 sm:col-span-2">
                  <Label htmlFor="property">Property Status</Label>
                  <Select
                    value={profile.property}
                    onValueChange={(value) => handleProfileChange('property', value)}
                  >
                    <SelectTrigger id="property">
                      <SelectValue />
                    </SelectTrigger>
                    <SelectContent>
                      <SelectItem value="own">Own</SelectItem>
                      <SelectItem value="rent">Rent</SelectItem>
                      <SelectItem value="none">None</SelectItem>
                    </SelectContent>
                  </Select>
                </div>
              </div>

              <div className="pt-4 border-t border-border">
                <Button variant="gold" className="w-full sm:w-auto" onClick={handleSaveProfile} disabled={isSavingProfile}>
                  {isSavingProfile ? (
                    <><Loader2 className="w-4 h-4 mr-2 animate-spin" />Saving...</>
                  ) : (
                    "Save Changes"
                  )}
                </Button>
              </div>
            </div>

            {/* Executor / Trusted Contact Section */}
            <div className="glass-card p-6 space-y-4">
              <div className="flex items-center gap-2 pb-4 border-b border-border">
                <Shield className="w-5 h-5 text-primary" />
                <h3 className="font-display font-semibold">Executor &amp; Trusted Contact</h3>
              </div>
              <p className="text-sm text-muted-foreground">
                Name someone who should hold a copy of your insurance portfolio — an executor, spouse, or attorney.
                If anything happens to you, they'll have everything they need to help your family make claims.
                You can send them an up-to-date copy anytime.
              </p>
              <div className="grid gap-4 sm:grid-cols-2">
                <div className="space-y-2">
                  <Label htmlFor="executorName">Executor name</Label>
                  <Input
                    id="executorName"
                    placeholder="e.g. Jane Smith"
                    value={profile.executorName}
                    onChange={(e) => handleProfileChange("executorName", e.target.value)}
                  />
                </div>
                <div className="space-y-2">
                  <Label htmlFor="executorEmail">Executor email</Label>
                  <Input
                    id="executorEmail"
                    type="email"
                    placeholder="jane@example.com"
                    value={profile.executorEmail}
                    onChange={(e) => handleProfileChange("executorEmail", e.target.value)}
                  />
                </div>
              </div>
              <div className="flex flex-col sm:flex-row gap-2">
                <Button variant="gold" onClick={handleSaveProfile} disabled={isSavingProfile}>
                  {isSavingProfile ? <><Loader2 className="w-4 h-4 mr-2 animate-spin" />Saving...</> : "Save executor"}
                </Button>
                <Button
                  variant="outline"
                  disabled={sendingExecutor || !profile.executorEmail || policies.length === 0}
                  onClick={handleSendToExecutor}
                >
                  {sendingExecutor
                    ? <><Loader2 className="w-4 h-4 mr-2 animate-spin" />Sending…</>
                    : <><Send className="w-4 h-4 mr-2" />Send portfolio copy now</>}
                </Button>
              </div>
              {policies.length === 0 && (
                <p className="text-xs text-muted-foreground">Add at least one policy before sending a portfolio.</p>
              )}
            </div>

            {/* Household & Coverage Section */}
            <div className="glass-card p-6 space-y-4">
              <div className="flex items-center gap-2 pb-4 border-b border-border">
                <Users className="w-5 h-5 text-primary" />
                <h3 className="font-display font-semibold">Household &amp; Coverage</h3>
              </div>
              <p className="text-sm text-muted-foreground">
                The people we use to match names across documents, infer the correct group carrier from each employer, and map spouse &amp; child coverage when you upload life insurance.
              </p>
              {household.people.length > 0 ? (
                <div className="flex flex-wrap gap-2">
                  {household.people.map((p) => (
                    <button
                      key={p.id}
                      onClick={() => navigate(`/person/${encodeURIComponent(p.name)}`)}
                      className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-muted/50 text-sm hover:bg-muted transition-colors"
                    >
                      {p.name}
                      {p.employer && <span className="text-muted-foreground">· {p.employer}</span>}
                    </button>
                  ))}
                </div>
              ) : (
                <p className="text-sm text-muted-foreground italic">No household members added yet.</p>
              )}
              <Button variant="outline" className="w-full sm:w-auto" onClick={() => setShowHousehold(true)}>
                <Pencil className="w-4 h-4 mr-2" />
                {household.people.length > 0 ? "Update household" : "Set up household"}
              </Button>
            </div>

            {/* Security Section */}
            <div className="glass-card p-6 space-y-4">
              <div className="flex items-center gap-2 pb-4 border-b border-border">
                <Shield className="w-5 h-5 text-primary" />
                <h3 className="font-display font-semibold">Security</h3>
              </div>

              <div className="flex flex-wrap gap-2">
                <Button variant="outline" className="w-full sm:w-auto" onClick={handleChangePassword}>
                  Change Password
                </Button>
                
                <Button 
                  variant="destructive" 
                  className="w-full sm:w-auto"
                  onClick={handleLogout}
                >
                  <LogOut className="w-4 h-4 mr-2" />
                  Sign Out
                </Button>
              </div>

              {/* Data Management */}
              <div className="pt-4 border-t border-border space-y-4">
                <h4 className="text-sm font-medium">Data Management</h4>

                <div>
                  <p className="text-sm text-muted-foreground mb-2">
                    Start over with the first-login setup: clears your household (names,
                    employers, salaries) and replays the intro. Your account and saved
                    policies are kept — delete policies from My Policies if you want a
                    fully clean slate.
                  </p>
                  <Button
                    variant="outline"
                    className="w-full sm:w-auto"
                    onClick={() => setShowResetDialog(true)}
                  >
                    <RotateCcw className="w-4 h-4 mr-2" />
                    Reset First-Run Experience
                  </Button>
                </div>

                <div>
                  <p className="text-sm text-muted-foreground mb-2">
                    Permanently delete your account and all associated policy data. This cannot be undone.
                  </p>
                  <Button
                    variant="destructive"
                    className="w-full sm:w-auto"
                    onClick={() => setShowDeleteDialog(true)}
                  >
                    <Trash2 className="w-4 h-4 mr-2" />
                    Delete Account
                  </Button>
                </div>
              </div>
            </div>
          </TabsContent>

          {/* App Settings Tab */}
          <TabsContent value="settings" className="space-y-6">
            {/* Appearance — Midnight is the one Policy Blackbox look */}
            <div className="glass-card p-6 space-y-2">
              <h3 className="font-display font-semibold flex items-center gap-2">
                <Moon className="w-5 h-5 text-primary" />
                Appearance
              </h3>
              <p className="text-sm text-muted-foreground">
                Policy Blackbox uses the Midnight theme — designed for clarity and calm.
              </p>
            </div>

            {/* Notifications */}
            <div className="glass-card p-6 space-y-6">
              <h3 className="font-display font-semibold flex items-center gap-2">
                <Bell className="w-5 h-5 text-primary" />
                Notifications
              </h3>
              
              <div className="space-y-4">
                <div className="flex items-center justify-between py-2">
                  <div>
                    <p className="font-medium">Policy Reminders</p>
                    <p className="text-sm text-muted-foreground">Get reminded about policy reviews</p>
                  </div>
                  <Switch
                    checked={notifications.policyReminders}
                    onCheckedChange={(v) => handleNotificationChange('policyReminders', v)}
                  />
                </div>

                <div className="flex items-center justify-between py-2 border-t border-border pt-4">
                  <div>
                    <p className="font-medium">Expiration Alerts</p>
                    <p className="text-sm text-muted-foreground">Notify when policies are expiring soon</p>
                  </div>
                  <Switch
                    checked={notifications.expirationAlerts}
                    onCheckedChange={(v) => handleNotificationChange('expirationAlerts', v)}
                  />
                </div>

                <div className="flex items-center justify-between py-2 border-t border-border pt-4">
                  <div>
                    <p className="font-medium">Premium Due Reminders</p>
                    <p className="text-sm text-muted-foreground">Remind when premiums are coming due</p>
                  </div>
                  <Switch
                    checked={notifications.premiumDue}
                    onCheckedChange={(v) => handleNotificationChange('premiumDue', v)}
                  />
                </div>

                <div className="flex items-center justify-between py-2 border-t border-border pt-4">
                  <div>
                    <p className="font-medium">Health Score Updates</p>
                    <p className="text-sm text-muted-foreground">Get notified when your score changes</p>
                  </div>
                  <Switch
                    checked={notifications.healthScoreUpdates}
                    onCheckedChange={(v) => handleNotificationChange('healthScoreUpdates', v)}
                  />
                </div>

                <div className="flex items-center justify-between py-2 border-t border-border pt-4">
                  <div>
                    <p className="font-medium">Marketing & Tips</p>
                    <p className="text-sm text-muted-foreground">Receive insurance tips and product updates</p>
                  </div>
                  <Switch
                    checked={notifications.marketingEmails}
                    onCheckedChange={(v) => handleNotificationChange('marketingEmails', v)}
                  />
                </div>
              </div>
            </div>

            {/* Sound effects */}
            <div className="glass-card p-6">
              <h3 className="font-display font-semibold flex items-center gap-2 mb-4">
                <Volume2 className="w-5 h-5 text-primary" />
                Sound
              </h3>
              <div className="flex items-center justify-between py-2">
                <div>
                  <p className="font-medium">Sound effects</p>
                  <p className="text-sm text-muted-foreground">Subtle tones for key moments, like saving your first policy</p>
                </div>
                <Switch
                  checked={soundOn}
                  onCheckedChange={(v) => {
                    setSoundOn(v);
                    setSoundsMuted(!v);
                    if (v) playSound("reveal"); // preview when turning on
                  }}
                />
              </div>
            </div>

            {/* Bank Connection — hidden until Plaid production is approved */}
            {import.meta.env.VITE_PLAID_ENV === "production" && (
              <div className="glass-card p-6">
                <h3 className="font-display font-semibold flex items-center gap-2 mb-4">
                  <Landmark className="w-5 h-5 text-primary" />
                  Bank Connection
                </h3>
                <div className="flex items-center justify-between py-2">
                  <div>
                    <p className="font-medium">Connect Bank Account</p>
                    <p className="text-sm text-muted-foreground">Find insurance premiums in your transactions via Plaid</p>
                  </div>
                  <Link to="/bank-connect">
                    <Button variant="outline" size="sm">Manage</Button>
                  </Link>
                </div>
              </div>
            )}
          </TabsContent>
        </Tabs>
      </main>

      <HouseholdModal
        open={showHousehold}
        mode="edit"
        initialPeople={household.people}
        onOpenChange={setShowHousehold}
        onSave={(people) => saveHousehold(people, true)}
      />

      <AlertDialog open={showResetDialog} onOpenChange={setShowResetDialog}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>Reset your first-run experience?</AlertDialogTitle>
            <AlertDialogDescription>
              This clears your household — names, employers, and salaries — and replays the
              intro setup. Your account and saved policies are kept. This can't be undone.
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel>Cancel</AlertDialogCancel>
            <AlertDialogAction onClick={handleResetOnboarding}>Yes, reset</AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>

      <AlertDialog open={showDeleteDialog} onOpenChange={setShowDeleteDialog}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>Delete your account?</AlertDialogTitle>
            <AlertDialogDescription>
              This will permanently delete your account and all saved policies. There is no way to recover your data after this action.
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel disabled={isDeletingAccount}>Cancel</AlertDialogCancel>
            <AlertDialogAction
              className="bg-destructive text-destructive-foreground hover:bg-destructive/90"
              onClick={handleDeleteAccount}
              disabled={isDeletingAccount}
            >
              {isDeletingAccount ? (
                <>
                  <Loader2 className="w-4 h-4 mr-2 animate-spin" />
                  Deleting...
                </>
              ) : (
                "Yes, delete my account"
              )}
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </div>
  );
}
