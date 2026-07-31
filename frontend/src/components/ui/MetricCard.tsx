import { clsx } from "clsx";
import type { LucideIcon } from "lucide-react";

interface MetricCardProps {
  label: string;
  value: string;
  icon: LucideIcon;
  accent?: "blue" | "purple" | "teal" | "amber" | "rose";
  trend?: string;
  trendDirection?: "up" | "down" | "neutral";
}

const ACCENTS: Record<string, string> = {
  blue: "text-accent-blue bg-accent-blue/10",
  purple: "text-accent-purple bg-accent-purple/10",
  teal: "text-accent-teal bg-accent-teal/10",
  amber: "text-amber-400 bg-amber-400/10",
  rose: "text-rose-400 bg-rose-400/10"
};

export function MetricCard({ label, value, icon: Icon, accent = "blue", trend, trendDirection = "neutral" }: MetricCardProps) {
  return (
    <div className="glass-panel p-5">
      <div className="flex items-start justify-between">
        <div>
          <p className="text-xs font-medium uppercase tracking-wider text-slate-400">{label}</p>
          <p className="mt-2 text-2xl font-semibold text-white">{value}</p>
        </div>
        <div className={clsx("rounded-lg p-2.5", ACCENTS[accent])}>
          <Icon size={20} strokeWidth={2} />
        </div>
      </div>
      {trend && (
        <p
          className={clsx(
            "mt-3 text-xs font-medium",
            trendDirection === "up" && "text-accent-teal",
            trendDirection === "down" && "text-rose-400",
            trendDirection === "neutral" && "text-slate-400"
          )}
        >
          {trend}
        </p>
      )}
    </div>
  );
}
