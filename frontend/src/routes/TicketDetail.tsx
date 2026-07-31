import { useEffect, useState } from "react";
import { useParams } from "react-router-dom";
import { AppShell } from "../components/ui/AppShell";
import { Skeleton } from "../components/ui/Skeleton";
import { EmptyState } from "../components/ui/EmptyState";
import { TicketDetailPanel } from "../components/tickets/TicketDetailPanel";
import { api, type TicketDetail as TicketDetailType } from "../lib/api";
import { useRole } from "../hooks/useRole";

export default function TicketDetail() {
  const { id } = useParams<{ id: string }>();
  const { role } = useRole();
  const [ticket, setTicket] = useState<TicketDetailType | null>(null);
  const [isLoading, setIsLoading] = useState(true);
  const [isFallback, setIsFallback] = useState(false);
  const [updating, setUpdating] = useState(false);

  useEffect(() => {
    if (!id) return;
    let cancelled = false;
    setIsLoading(true);
    api.getTicketById(role, Number(id)).then((result) => {
      if (cancelled) return;
      setTicket(result.data);
      setIsFallback(result.isFallback);
      setIsLoading(false);
    });
    return () => {
      cancelled = true;
    };
  }, [id, role]);

  const handleStatusChange = async (status: string) => {
    if (!id) return;
    setUpdating(true);
    const result = await api.updateTicketStatus(role, Number(id), status);
    const detail = await api.getTicketById(role, Number(id));
    setTicket(detail.data);
    setIsFallback(result.isFallback || detail.isFallback);
    setUpdating(false);
  };

  return (
    <AppShell title="Ticket Detail" isFallback={isFallback}>
      {isLoading ? (
        <Skeleton className="h-96 w-full" />
      ) : !ticket || !ticket.id ? (
        <EmptyState title="Ticket not found" />
      ) : (
        <TicketDetailPanel ticket={ticket} onStatusChange={handleStatusChange} updating={updating} />
      )}
    </AppShell>
  );
}
