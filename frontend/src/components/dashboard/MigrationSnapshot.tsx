import { Waypoints } from "lucide-react";
import { Link } from "react-router-dom";
import { Card } from "../ui/Card";
import type { DashboardSummary } from "../../lib/api";

const ROWS: { key: keyof DashboardSummary["migrationProgress"]; label: string; color: string }[] = [
  { key: "completedItems", label: "Completed", color: "bg-accent-teal" },
  { key: "inProgressItems", label: "In Progress", color: "bg-accent-blue" },
  { key: "readyForReviewItems", label: "Ready for Review", color: "bg-accent-purple" },
  { key: "blockedItems", label: "Blocked", color: "bg-rose-500" },
  { key: "notStartedItems", label: "Not Started", color: "bg-slate-500" }
];

export function MigrationSnapshot({ data }: { data: DashboardSummary }) {
  const total = data.migrationProgress.totalItems || 1;

  return (
    <Card
      title="Migration Snapshot"
      subtitle={`${data.migrationProgress.totalItems} tracked screens/capabilities`}
      icon={<Waypoints size={16} />}
      actions={
        <Link to="/migration" className="text-xs font-medium text-accent-blue hover:underline">
          View tracker &rarr;
        </Link>
      }
    >
      <div className="space-y-3">
        <div className="flex h-2.5 w-full overflow-hidden rounded-full bg-base-700">
          {ROWS.map((row) => (
            <div
              key={row.key}
              className={row.color}
              style={{ width: `${(Number(data.migrationProgress[row.key]) / total) * 100}%` }}
            />
          ))}
        </div>
        <ul className="grid grid-cols-2 gap-x-4 gap-y-2 text-xs">
          {ROWS.map((row) => (
            <li key={row.key} className="flex items-center justify-between">
              <span className="flex items-center gap-1.5 text-slate-400">
                <span className={`h-2 w-2 rounded-full ${row.color}`} />
                {row.label}
              </span>
              <span className="font-medium text-slate-200">{data.migrationProgress[row.key]}</span>
            </li>
          ))}
        </ul>
      </div>
    </Card>
  );
}
