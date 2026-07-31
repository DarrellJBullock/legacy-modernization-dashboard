import { AlertTriangle, ArrowLeft } from "lucide-react";
import { Link } from "react-router-dom";
import { Card } from "../ui/Card";
import { Button } from "../ui/Button";
import { StatusPill } from "../ui/StatusPill";
import { TicketTimeline } from "./TicketTimeline";
import { formatDateTime } from "../../lib/formatters";
import type { TicketDetail } from "../../lib/api";

const STATUSES = ["New", "Open", "In Review", "Waiting on Approval", "Resolved", "Closed"];

interface TicketDetailPanelProps {
  ticket: TicketDetail;
  onStatusChange: (status: string) => void;
  updating?: boolean;
}

export function TicketDetailPanel({ ticket, onStatusChange, updating }: TicketDetailPanelProps) {
  return (
    <div className="space-y-6">
      <Link to="/tickets" className="inline-flex items-center gap-1.5 text-sm text-slate-400 hover:text-white">
        <ArrowLeft size={15} /> Back to ticket queue
      </Link>

      <div className="grid grid-cols-1 gap-6 lg:grid-cols-3">
        <Card className="lg:col-span-2" title={`${ticket.ticketNumber} · ${ticket.subject}`}>
          <p className="text-sm text-slate-400">{ticket.description}</p>

          <div className="mt-4 flex flex-wrap items-center gap-2">
            <StatusPill value={ticket.status} kind="status" />
            <StatusPill value={ticket.priority} kind="priority" />
            {ticket.slaBreached && (
              <span className="inline-flex items-center gap-1 rounded-full border border-rose-500/30 bg-rose-500/10 px-2.5 py-0.5 text-xs font-medium text-rose-400">
                <AlertTriangle size={12} /> SLA breached
              </span>
            )}
          </div>

          <dl className="mt-5 grid grid-cols-2 gap-4 text-sm sm:grid-cols-3">
            <div>
              <dt className="text-xs text-slate-500">Department</dt>
              <dd className="text-slate-200">{ticket.departmentName}</dd>
            </div>
            <div>
              <dt className="text-xs text-slate-500">Requested By</dt>
              <dd className="text-slate-200">{ticket.requestedByName}</dd>
            </div>
            <div>
              <dt className="text-xs text-slate-500">Assigned To</dt>
              <dd className="text-slate-200">{ticket.assignedToName}</dd>
            </div>
            <div>
              <dt className="text-xs text-slate-500">SLA Due</dt>
              <dd className="text-slate-200">{formatDateTime(ticket.slaDueAt)}</dd>
            </div>
            <div>
              <dt className="text-xs text-slate-500">Legacy Source</dt>
              <dd className="font-mono text-xs text-slate-400">{ticket.legacySourceScreen}</dd>
            </div>
            <div>
              <dt className="text-xs text-slate-500">Approval</dt>
              <dd className="text-slate-200">{ticket.approval?.decision ?? "No approval on record"}</dd>
            </div>
          </dl>

          <div className="mt-6 border-t border-base-700/50 pt-5">
            <h4 className="mb-3 text-xs font-semibold uppercase tracking-wider text-slate-500">Comments</h4>
            <TicketTimeline comments={ticket.comments} />
          </div>
        </Card>

        <Card title="Update Status" subtitle="Audit-logged via TICKET_UPDATED">
          <div className="space-y-2">
            {STATUSES.map((s) => (
              <Button
                key={s}
                variant={s === ticket.status ? "primary" : "secondary"}
                size="sm"
                className="w-full justify-start"
                disabled={updating}
                onClick={() => onStatusChange(s)}
              >
                {s}
              </Button>
            ))}
          </div>
        </Card>
      </div>
    </div>
  );
}
