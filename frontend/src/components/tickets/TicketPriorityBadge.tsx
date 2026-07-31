import { StatusPill } from "../ui/StatusPill";

export function TicketPriorityBadge({ priority }: { priority: string }) {
  return <StatusPill value={priority} kind="priority" />;
}
