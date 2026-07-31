import { MessageSquare } from "lucide-react";
import { EmptyState } from "../ui/EmptyState";
import { formatDateTime } from "../../lib/formatters";
import type { TicketComment } from "../../lib/api";

export function TicketTimeline({ comments }: { comments: TicketComment[] }) {
  if (comments.length === 0) {
    return <EmptyState title="No comments yet" icon={MessageSquare} />;
  }

  return (
    <ol className="space-y-4">
      {comments.map((c) => (
        <li key={c.id} className="relative border-l border-base-600/60 pl-4">
          <span className="absolute -left-[5px] top-1.5 h-2.5 w-2.5 rounded-full bg-accent-blue" />
          <div className="flex items-center justify-between gap-2">
            <span className="text-sm font-medium text-slate-100">{c.authorName || "Unknown"}</span>
            <span className="text-xs text-slate-500">{formatDateTime(c.createdAt)}</span>
          </div>
          <p className="mt-1 text-sm text-slate-400">{c.body}</p>
        </li>
      ))}
    </ol>
  );
}
