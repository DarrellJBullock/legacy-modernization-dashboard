import { StatusPill } from "../ui/StatusPill";

export function TicketStatusBadge({ status }: { status: string }) {
  return <StatusPill value={status} kind="status" />;
}
