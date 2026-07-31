import { AlertTriangle } from "lucide-react";
import { useNavigate } from "react-router-dom";
import { Table, type TableColumn } from "../ui/Table";
import { EmptyState } from "../ui/EmptyState";
import { TicketStatusBadge } from "./TicketStatusBadge";
import { TicketPriorityBadge } from "./TicketPriorityBadge";
import { formatDateTime } from "../../lib/formatters";
import type { Ticket } from "../../lib/api";

export function TicketTable({ tickets }: { tickets: Ticket[] }) {
  const navigate = useNavigate();

  if (tickets.length === 0) {
    return <EmptyState title="No tickets found" description="Try adjusting your search or filters." />;
  }

  const columns: TableColumn<Ticket>[] = [
    { key: "ticketNumber", header: "Ticket", render: (t) => <span className="font-mono text-xs text-slate-400">{t.ticketNumber}</span> },
    {
      key: "subject",
      header: "Subject",
      render: (t) => (
        <div className="flex items-center gap-2">
          <span className="font-medium text-slate-100">{t.subject}</span>
          {t.slaBreached && <AlertTriangle size={13} className="shrink-0 text-rose-400" aria-label="SLA breached" />}
        </div>
      )
    },
    { key: "status", header: "Status", render: (t) => <TicketStatusBadge status={t.status} /> },
    { key: "priority", header: "Priority", render: (t) => <TicketPriorityBadge priority={t.priority} /> },
    { key: "department", header: "Department", render: (t) => <span className="text-slate-400">{t.departmentName}</span> },
    { key: "assignedTo", header: "Assigned To", render: (t) => <span className="text-slate-400">{t.assignedToName}</span> },
    { key: "updatedAt", header: "Updated", render: (t) => <span className="text-xs text-slate-500">{formatDateTime(t.updatedAt)}</span> }
  ];

  return <Table columns={columns} rows={tickets} getRowKey={(t) => t.id} onRowClick={(t) => navigate(`/tickets/${t.id}`)} />;
}
