import { useEffect } from "react";
import { Link, useNavigate } from "react-router-dom";
import { Button } from "@/components/ui/button";
import { Eye } from "lucide-react";
import { Logo } from "@/components/Logo";
import { auth } from "@/lib/firebase";
import { onAuthStateChanged } from "firebase/auth";
import { AuthForm } from "@/components/auth/AuthForm";

export default function Login() {
  const navigate = useNavigate();

  useEffect(() => {
    const unsub = onAuthStateChanged(auth, (user) => {
      if (user) navigate("/dashboard");
    });
    return unsub;
  }, [navigate]);

  return (
    <div className="min-h-screen flex items-center justify-center px-4 py-12 bg-background">
      <div className="absolute inset-0 pointer-events-none overflow-hidden">
        <div className="absolute top-1/4 left-1/2 -translate-x-1/2 w-[600px] h-[600px] bg-primary/5 rounded-full blur-[100px]" />
      </div>

      <div className="relative z-10 w-full max-w-md">
        <Link to="/" className="flex items-center justify-center gap-3 mb-8">
          <Logo className="h-12 w-auto" />
          <span className="font-display font-bold text-2xl">Policy Blackbox</span>
        </Link>

        <div className="glass-card p-8">
          <div className="text-center mb-8">
            <div className="text-xs font-semibold tracking-[0.14em] text-accent mb-1.5 text-center">POLICY BLACKBOX</div>
            <h1 className="font-display text-3xl font-bold mb-2 text-center">Welcome <span className="text-gradient-gold">back.</span></h1>
            <p className="text-muted-foreground">Sign in to manage your policies</p>
          </div>

          <AuthForm onSuccess={() => navigate("/dashboard")} />

          <div className="relative my-6">
            <div className="absolute inset-0 flex items-center"><div className="w-full border-t border-border" /></div>
            <div className="relative flex justify-center text-xs uppercase">
              <span className="bg-card px-2 text-muted-foreground">explore first</span>
            </div>
          </div>

          <Link to="/demo">
            <Button variant="outline" size="lg" className="w-full gap-3 h-12">
              <Eye className="w-5 h-5" />
              View Demo Dashboard
            </Button>
          </Link>
        </div>

        <p className="text-center text-xs text-muted-foreground mt-6">
          By signing in, you agree to our{" "}
          <Link to="/terms" className="underline hover:text-foreground">Terms of Service</Link>
          {" "}and{" "}
          <Link to="/privacy" className="underline hover:text-foreground">Privacy Policy</Link>
        </p>
      </div>
    </div>
  );
}
