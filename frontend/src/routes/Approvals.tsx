import { useEffect, useState } from "react";
import { AppShell } from "../components/ui/AppShell";
import { Skeleton } from "../components/ui/Skeleton";
import { EmptyState } from "../components/ui/EmptyState";
import { Table, type TableColumn } from "../components/ui/Table";
import { StatusPill } from "../components/ui/StatusPill";
import { Button } from "../components/ui/Button";
import { formatDateTime } from "../lib/formatters";
import { api, type Approval } from "../lib/api";
import { useRole } from "../hooks/useRole";

export default function Approvals() {
  const { role } = useRole();
  const [approvals, setApprovals] = useState<Approval[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [isFallback, setIsFallback] = useState(false);
  const [busyId, setBusyId] = useState<number | null>(null);

  const load = () => {
    setIsLoading(true);
    api.getApprovals(role).then((result) => {
      setApprovals(result.data.approvals);
      setIsFallback(result.isFallback);
      setIsLoading(false);
    });
  };

  useEffect(load, [role]);

  const decide = async (id: number, decision: "Approved" | "Rejected") => {
    setBusyId(id);
    await api.decideApproval(role, id, decision, `Decided from React dashboard as ${decision.toLowerCase()}.`);
    load();
    setBusyId(null);
  };

  const columns: TableColumn<Approval>[] = [
    { key: "ticketSubject", header: "Ticket", render: (a) => <span className="font-medium text-slate-100">{a.ticketSubject}</span> },
    { key: "requestedByName", header: "Requested By", render: (a) => <span className="text-slate-400">{a.requestedByName}</span> },
    { key: "approverName", header: "Approver", render: (a) => <span className="text-slate-400">{a.approverName}</span> },
    { key: "decision", header: "Decision", render: (a) => <StatusPill value={a.decision} kind="status" /> },
    { key: "createdAt", header: "Requested", render: (a) => <span className="text-xs text-slate-500">{formatDateTime(a.createdAt)}</span> },
    {
      key: "actions",
      header: "",
      render: (a) =>
        a.decision === "Pending" ? (
          <div className="flex gap-2">
            <Button size="sm" variant="primary" disabled={busyId === a.id} onClick={() => decide(a.id, "Approved")}>
              Approve
            </Button>
            <Button size="sm" variant="danger" disabled={busyId === a.id} onClick={() => decide(a.id, "Rejected")}>
              Reject
            </Button>
          </div>
        ) : (
          <span className="text-xs text-slate-500">{a.decisionNotes}</span>
        )
    }
  ];

  return (
    <AppShell title="Approvals" isFallback={isFallback}>
      {isLoading ? (
        <Skeleton className="h-96 w-full" />
      ) : approvals.length === 0 ? (
        <EmptyState title="No approval requests" />
      ) : (
        <Table columns={columns} rows={approvals} getRowKey={(a) => a.id} />
      )}
    </AppShell>
  );
}
