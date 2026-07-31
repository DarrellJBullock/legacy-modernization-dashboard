import { AlertOctagon, CheckCircle2, Gauge, Ticket } from "lucide-react";
import { MetricCard } from "../ui/MetricCard";
import type { DashboardSummary } from "../../lib/api";

export function KpiGrid({ data }: { data: DashboardSummary }) {
  return (
    <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-4">
      <MetricCard
        label="Open Tickets"
        value={String(data.openTickets)}
        icon={Ticket}
        accent="blue"
        trend={`${data.openCriticalTickets} critical, ${data.breachedTickets} SLA breached`}
        trendDirection={data.breachedTickets > 0 ? "down" : "neutral"}
      />
      <MetricCard
        label="SLA Compliance"
        value={`${data.slaCompliancePct}%`}
        icon={Gauge}
        accent="teal"
        trend={`${data.avgResolutionHours}h avg resolution`}
        trendDirection={data.slaCompliancePct >= 90 ? "up" : "down"}
      />
      <MetricCard
        label="Migration Complete"
        value={`${data.migrationProgress.completedPct}%`}
        icon={CheckCircle2}
        accent="purple"
        trend={`${data.migrationProgress.completedItems}/${data.migrationProgress.totalItems} screens migrated`}
        trendDirection="up"
      />
      <MetricCard
        label="Legacy Risk Score"
        value={`${data.legacyRiskScore.legacyRiskScore}`}
        icon={AlertOctagon}
        accent={data.legacyRiskScore.legacyRiskScore >= 60 ? "rose" : "amber"}
        trend={`${data.legacyRiskScore.criticalCount} critical-risk items open`}
        trendDirection={data.legacyRiskScore.legacyRiskScore >= 60 ? "down" : "neutral"}
      />
    </div>
  );
}
