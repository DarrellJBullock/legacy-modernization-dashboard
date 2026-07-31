import { AlertOctagon } from "lucide-react";
import { Card } from "../ui/Card";
import type { DashboardSummary } from "../../lib/api";

export function LegacyRiskCard({ data }: { data: DashboardSummary }) {
  const risk = data.legacyRiskScore;
  const level = risk.legacyRiskScore >= 70 ? "Critical" : risk.legacyRiskScore >= 50 ? "High" : risk.legacyRiskScore >= 25 ? "Medium" : "Low";
  const color = level === "Critical" || level === "High" ? "text-rose-400" : level === "Medium" ? "text-amber-400" : "text-accent-teal";

  return (
    <Card title="Legacy Risk Score" subtitle="Weighted by risk level of open migration items" icon={<AlertOctagon size={16} />}>
      <div className="flex items-center gap-5">
        <div className="relative flex h-20 w-20 shrink-0 items-center justify-center rounded-full border-4 border-base-700">
          <span className={`text-xl font-bold ${color}`}>{risk.legacyRiskScore}</span>
        </div>
        <div className="space-y-1 text-xs">
          <p className={`font-semibold ${color}`}>{level} risk</p>
          <p className="text-slate-400">{risk.criticalCount} critical &middot; {risk.highCount} high</p>
          <p className="text-slate-400">{risk.mediumCount} medium &middot; {risk.lowCount} low</p>
        </div>
      </div>
      <p className="mt-4 text-xs text-slate-500">
        Also tracked: {data.technicalDebtScore} technical debt score, {data.technicalDebtEffortDays} estimated effort-days remaining.
      </p>
    </Card>
  );
}
