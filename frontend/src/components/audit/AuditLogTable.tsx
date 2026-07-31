import { Table, type TableColumn } from "../ui/Table";
import { EmptyState } from "../ui/EmptyState";
import { AuditEventBadge } from "./AuditEventBadge";
import { formatDateTime } from "../../lib/formatters";
import type { AuditEvent } from "../../lib/api";

export function AuditLogTable({ events }: { events: AuditEvent[] }) {
  if (events.length === 0) {
    return <EmptyState title="No audit events" description="No events match the current filter." />;
  }

  const columns: TableColumn<AuditEvent>[] = [
    { key: "createdAt", header: "Timestamp", render: (e) => <span className="text-xs text-slate-400">{formatDateTime(e.createdAt)}</span> },
    { key: "userName", header: "User", render: (e) => e.userName || "System" },
    { key: "roleName", header: "Role", render: (e) => <span className="text-slate-400">{e.roleName || "-"}</span> },
    { key: "eventType", header: "Action", render: (e) => <AuditEventBadge eventType={e.eventType} status={e.status} /> },
    { key: "resource", header: "Resource", render: (e) => <span className="text-slate-400">{e.resourceType}{e.resourceId ? ` #${e.resourceId}` : ""}</span> },
    {
      key: "status",
      header: "Status",
      render: (e) => (
        <span className={e.status === "FAILURE" ? "font-medium text-rose-400" : "font-medium text-accent-teal"}>{e.status}</span>
      )
    }
  ];

  return <Table columns={columns} rows={events} getRowKey={(e) => e.id} />;
}
