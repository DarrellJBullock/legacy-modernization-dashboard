import { Table, type TableColumn } from "../ui/Table";
import { EmptyState } from "../ui/EmptyState";
import { StatusPill } from "../ui/StatusPill";
import type { TechnicalDebtItem } from "../../lib/api";

export function TechnicalDebtScorecard({ items }: { items: TechnicalDebtItem[] }) {
  if (items.length === 0) {
    return <EmptyState title="No technical debt items" />;
  }

  const columns: TableColumn<TechnicalDebtItem>[] = [
    { key: "priority", header: "#", render: (d) => <span className="font-mono text-xs text-slate-500">{d.refactorPriority}</span> },
    {
      key: "title",
      header: "Item",
      render: (d) => (
        <div>
          <p className="font-medium text-slate-100">{d.title}</p>
          <p className="text-[11px] text-slate-500">{d.area}</p>
        </div>
      )
    },
    { key: "severity", header: "Severity", render: (d) => <StatusPill value={d.severity} kind="risk" /> },
    { key: "businessImpact", header: "Business Impact", render: (d) => <span className="text-xs text-slate-400">{d.businessImpact}</span> },
    { key: "recommendation", header: "Recommendation", render: (d) => <span className="text-xs text-slate-400">{d.recommendation}</span> },
    { key: "effort", header: "Est. Effort", render: (d) => <span className="text-slate-300">{d.estimatedEffortDays}d</span> }
  ];

  return <Table columns={columns} rows={items} getRowKey={(d) => d.id} />;
}
