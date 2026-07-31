import { Card } from "../ui/Card";
import { Gauge } from "lucide-react";
import type { DashboardSummary } from "../../lib/api";

export function SlaSummary({ data }: { data: DashboardSummary }) {
  const compliance = data.slaCompliancePct;
  const barColor = compliance >= 95 ? "bg-accent-teal" : compliance >= 85 ? "bg-accent-blue" : "bg-rose-500";

  return (
    <Card title="SLA Compliance" subtitle="Rolling monthly average across all departments" icon={<Gauge size={16} />}>
      <div className="space-y-3">
        <div className="flex items-end justify-between">
          <span className="text-3xl font-semibold text-white">{compliance}%</span>
          <span className="text-xs text-slate-400">{data.avgResolutionHours}h avg resolution time</span>
        </div>
        <div className="h-2.5 w-full overflow-hidden rounded-full bg-base-700">
          <div className={`h-full rounded-full ${barColor}`} style={{ width: `${Math.min(compliance, 100)}%` }} />
        </div>
        <div className="grid grid-cols-3 gap-3 pt-2 text-center">
          <div>
            <p className="text-lg font-semibold text-white">{data.totalTickets}</p>
            <p className="text-[11px] text-slate-500">Total tickets</p>
          </div>
          <div>
            <p className="text-lg font-semibold text-white">{data.openTickets}</p>
            <p className="text-[11px] text-slate-500">Open</p>
          </div>
          <div>
            <p className="text-lg font-semibold text-rose-400">{data.breachedTickets}</p>
            <p className="text-[11px] text-slate-500">SLA breached</p>
          </div>
        </div>
      </div>
    </Card>
  );
}
