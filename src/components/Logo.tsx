import { Box } from "lucide-react";

interface LogoProps {
  className?: string;
}

export function Logo({ className = "h-10 w-10" }: LogoProps) {
  return <Box className={`${className} text-primary`} />;
}
