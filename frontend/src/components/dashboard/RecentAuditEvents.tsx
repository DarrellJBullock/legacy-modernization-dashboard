import { ScrollText } from "lucide-react";
import { Link } from "react-router-dom";
import { Card } from "../ui/Card";
import { EmptyState } from "../ui/EmptyState";
import { AuditEventBadge } from "../audit/AuditEventBadge";
import { formatRelativeTime } from "../../lib/formatters";
import type { AuditEvent } from "../../lib/api";

export function RecentAuditEvents({ events }: { events: AuditEvent[] }) {
  return (
    <Card
      title="Recent Audit Activity"
      subtitle="Latest sensitive actions across the platform"
      icon={<ScrollText size={16} />}
      actions={
        <Link to="/audit-log" className="text-xs font-medium text-accent-blue hover:underline">
          View full log &rarr;
        </Link>
      }
    >
      {events.length === 0 ? (
        <EmptyState title="No recent activity" />
      ) : (
        <ul className="divide-y divide-base-700/50">
          {events.map((e) => (
            <li key={e.id} className="flex items-center justify-between gap-3 py-2.5 text-sm">
              <div className="flex items-center gap-2.5 min-w-0">
                <AuditEventBadge eventType={e.eventType} status={e.status} />
                <span className="truncate text-slate-300">
                  {e.userName || "System"} <span className="text-slate-500">&middot; {e.resourceType}</span>
                </span>
              </div>
              <span className="shrink-0 text-xs text-slate-500">{formatRelativeTime(e.createdAt)}</span>
            </li>
          ))}
        </ul>
      )}
    </Card>
  );
}
