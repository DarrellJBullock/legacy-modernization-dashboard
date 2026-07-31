import { useState } from "react";
import { Table, type TableColumn } from "../ui/Table";
import { EmptyState } from "../ui/EmptyState";
import { StatusPill } from "../ui/StatusPill";
import { RiskLevelBadge } from "./RiskLevelBadge";
import { formatDate } from "../../lib/formatters";
import type { MigrationItem } from "../../lib/api";

const STATUSES = ["Not Started", "In Progress", "Blocked", "Ready for Review", "Completed"];

interface MigrationChecklistProps {
  items: MigrationItem[];
  onStatusChange?: (id: number, status: string) => void;
}

export function MigrationChecklist({ items, onStatusChange }: MigrationChecklistProps) {
  if (items.length === 0) {
    return <EmptyState title="No migration items" description="Try a different status or risk filter." />;
  }

  const columns: TableColumn<MigrationItem>[] = [
    {
      key: "screenName",
      header: "Screen / Capability",
      render: (m) => (
        <div>
          <p className="font-medium text-slate-100">{m.screenName}</p>
          <p className="font-mono text-[11px] text-slate-500">{m.legacyPath} &rarr; {m.modernRoute}</p>
        </div>
      )
    },
    { key: "status", header: "Status", render: (m) => <StatusRow item={m} onStatusChange={onStatusChange} /> },
    { key: "riskLevel", header: "Risk", render: (m) => <RiskLevelBadge level={m.riskLevel} /> },
    { key: "ownerName", header: "Owner", render: (m) => <span className="text-slate-400">{m.ownerName}</span> },
    { key: "targetDate", header: "Target Date", render: (m) => <span className="text-slate-400">{formatDate(m.targetDate)}</span> },
    {
      key: "percentComplete",
      header: "Progress",
      render: (m) => (
        <div className="flex items-center gap-2">
          <div className="h-1.5 w-16 overflow-hidden rounded-full bg-base-700">
            <div className="h-full rounded-full bg-accent-blue" style={{ width: `${m.percentComplete}%` }} />
          </div>
          <span className="text-xs text-slate-400">{m.percentComplete}%</span>
        </div>
      )
    }
  ];

  return <Table columns={columns} rows={items} getRowKey={(m) => m.id} />;
}

function StatusRow({ item, onStatusChange }: { item: MigrationItem; onStatusChange?: (id: number, status: string) => void }) {
  const [open, setOpen] = useState(false);

  if (!onStatusChange) return <StatusPill value={item.status} kind="status" />;

  return (
    <div className="relative">
      <button onClick={() => setOpen((o) => !o)} className="cursor-pointer">
        <StatusPill value={item.status} kind="status" />
      </button>
      {open && (
        <>
          <div className="fixed inset-0 z-10" onClick={() => setOpen(false)} />
          <div className="absolute left-0 z-20 mt-1.5 w-44 rounded-lg border border-base-600/60 bg-base-850 p-1 shadow-glass">
            {STATUSES.map((s) => (
              <button
                key={s}
                onClick={() => {
                  onStatusChange(item.id, s);
                  setOpen(false);
                }}
                className="block w-full rounded-md px-2.5 py-1.5 text-left text-xs text-slate-300 hover:bg-base-700/60"
              >
                {s}
              </button>
            ))}
          </div>
        </>
      )}
    </div>
  );
}
