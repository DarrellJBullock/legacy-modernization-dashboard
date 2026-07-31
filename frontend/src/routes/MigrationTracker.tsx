import { useEffect, useState } from "react";
import { Cell, Pie, PieChart, ResponsiveContainer, Tooltip } from "recharts";
import { AppShell } from "../components/ui/AppShell";
import { Card } from "../components/ui/Card";
import { Skeleton } from "../components/ui/Skeleton";
import { MigrationChecklist } from "../components/modernization/MigrationChecklist";
import { api, type DashboardSummary, type MigrationItem } from "../lib/api";
import { useRole } from "../hooks/useRole";

const STATUSES = ["", "Not Started", "In Progress", "Blocked", "Ready for Review", "Completed"];
const RISKS = ["", "Low", "Medium", "High", "Critical"];

const CHART_COLORS: Record<string, string> = {
  Completed: "#2dd4bf",
  "In Progress": "#4c8dff",
  "Ready for Review": "#9b6bff",
  Blocked: "#f43f5e",
  "Not Started": "#64748b"
};

export default function MigrationTracker() {
  const { role } = useRole();
  const [status, setStatus] = useState("");
  const [riskLevel, setRiskLevel] = useState("");
  const [items, setItems] = useState<MigrationItem[]>([]);
  const [progress, setProgress] = useState<DashboardSummary["migrationProgress"] | null>(null);
  const [isLoading, setIsLoading] = useState(true);
  const [isFallback, setIsFallback] = useState(false);

  const load = () => {
    setIsLoading(true);
    api.getMigration(role, { status, riskLevel }).then((result) => {
      setItems(result.data.items);
      setProgress(result.data.progress);
      setIsFallback(result.isFallback);
      setIsLoading(false);
    });
  };

  useEffect(load, [role, status, riskLevel]);

  const handleStatusChange = async (id: number, newStatus: string) => {
    await api.updateMigrationStatus(role, id, newStatus);
    load();
  };

  const chartData = progress
    ? [
        { name: "Completed", value: progress.completedItems },
        { name: "In Progress", value: progress.inProgressItems },
        { name: "Ready for Review", value: progress.readyForReviewItems },
        { name: "Blocked", value: progress.blockedItems },
        { name: "Not Started", value: progress.notStartedItems }
      ].filter((d) => d.value > 0)
    : [];

  return (
    <AppShell title="Migration Tracker" isFallback={isFallback}>
      <div className="grid grid-cols-1 gap-6 lg:grid-cols-3">
        <Card title="Migration Progress" className="lg:col-span-1">
          {progress ? (
            <div className="flex flex-col items-center">
              <div className="h-48 w-full">
                <ResponsiveContainer width="100%" height="100%">
                  <PieChart>
                    <Pie
                      data={chartData}
                      dataKey="value"
                      nameKey="name"
                      innerRadius={50}
                      outerRadius={75}
                      paddingAngle={2}
                      isAnimationActive={false}
                    >
                      {chartData.map((entry) => (
                        <Cell key={entry.name} fill={CHART_COLORS[entry.name]} />
                      ))}
                    </Pie>
                    <Tooltip contentStyle={{ background: "#0e1320", border: "1px solid #28334a", borderRadius: 8, fontSize: 12 }} />
                  </PieChart>
                </ResponsiveContainer>
              </div>
              <p className="text-2xl font-semibold text-white">{progress.completedPct}%</p>
              <p className="text-xs text-slate-500">of {progress.totalItems} items completed</p>
            </div>
          ) : (
            <Skeleton className="h-48 w-full" />
          )}
        </Card>

        <Card title="Filters" className="lg:col-span-2">
          <div className="flex flex-col gap-3 sm:flex-row">
            <select
              value={status}
              onChange={(e) => setStatus(e.target.value)}
              className="flex-1 rounded-lg border border-base-600/60 bg-base-800/60 px-3 py-2 text-sm text-slate-200 focus:border-accent-blue focus:outline-none"
            >
              {STATUSES.map((s) => (
                <option key={s || "all"} value={s}>{s || "All statuses"}</option>
              ))}
            </select>
            <select
              value={riskLevel}
              onChange={(e) => setRiskLevel(e.target.value)}
              className="flex-1 rounded-lg border border-base-600/60 bg-base-800/60 px-3 py-2 text-sm text-slate-200 focus:border-accent-blue focus:outline-none"
            >
              {RISKS.map((r) => (
                <option key={r || "all"} value={r}>{r || "All risk levels"}</option>
              ))}
            </select>
          </div>
          <p className="mt-4 text-xs text-slate-500">
            Click a status badge in the table below to update a migration item's status. Every change is audit-logged
            via MIGRATION_STATUS_CHANGED.
          </p>
        </Card>
      </div>

      {isLoading ? <Skeleton className="h-96 w-full" /> : <MigrationChecklist items={items} onStatusChange={handleStatusChange} />}
    </AppShell>
  );
}
