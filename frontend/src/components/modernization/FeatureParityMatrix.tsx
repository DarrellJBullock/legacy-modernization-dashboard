import { Check, X } from "lucide-react";
import { Table, type TableColumn } from "../ui/Table";
import { EmptyState } from "../ui/EmptyState";
import { StatusPill } from "../ui/StatusPill";
import type { FeatureParityItem } from "../../lib/api";

export function FeatureParityMatrix({ items }: { items: FeatureParityItem[] }) {
  if (items.length === 0) {
    return <EmptyState title="No feature parity data" />;
  }

  const columns: TableColumn<FeatureParityItem>[] = [
    { key: "featureName", header: "Feature", render: (f) => <span className="font-medium text-slate-100">{f.featureName}</span> },
    {
      key: "legacySupported",
      header: "Legacy",
      render: (f) => (f.legacySupported ? <Check size={16} className="text-accent-teal" /> : <X size={16} className="text-slate-600" />)
    },
    {
      key: "modernSupported",
      header: "Modern",
      render: (f) => (f.modernSupported ? <Check size={16} className="text-accent-teal" /> : <X size={16} className="text-slate-600" />)
    },
    { key: "parityStatus", header: "Status", render: (f) => <StatusPill value={f.parityStatus} kind="parity" /> },
    { key: "notes", header: "Notes", render: (f) => <span className="text-xs text-slate-500">{f.notes}</span> }
  ];

  return <Table columns={columns} rows={items} getRowKey={(f) => f.id} />;
}
