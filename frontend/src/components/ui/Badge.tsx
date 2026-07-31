import { clsx } from "clsx";
import type { ReactNode } from "react";

interface BadgeProps {
  children: ReactNode;
  className?: string;
  variant?: "default" | "outline";
}

export function Badge({ children, className, variant = "default" }: BadgeProps) {
  return (
    <span
      className={clsx(
        "inline-flex items-center gap-1 rounded-full border px-2.5 py-0.5 text-xs font-medium whitespace-nowrap",
        variant === "default" && "bg-base-700/60 text-slate-200 border-base-600/60",
        variant === "outline" && "bg-transparent text-slate-300 border-base-500/60",
        className
      )}
    >
      {children}
    </span>
  );
}
