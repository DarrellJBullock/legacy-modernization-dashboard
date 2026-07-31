import { useEffect, useState } from "react";
import { AppShell } from "../components/ui/AppShell";
import { Card } from "../components/ui/Card";
import { Skeleton } from "../components/ui/Skeleton";
import { AuditLogTable } from "../components/audit/AuditLogTable";
import { api, type AuditEvent } from "../lib/api";
import { useRole } from "../hooks/useRole";

const EVENT_TYPES = [
  "", "TICKET_VIEWED", "TICKET_UPDATED", "APPROVAL_CHANGED", "ROLE_CHANGED", "LEGACY_PAGE_VIEWED",
  "MODERN_PAGE_VIEWED", "API_ENDPOINT_CALLED", "EXPORT_CREATED", "ACCESS_DENIED", "MIGRATION_STATUS_CHANGED"
];

export default function AuditLog() {
  const { role } = useRole();
  const [eventType, setEventType] = useState("");
  const [events, setEvents] = useState<AuditEvent[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [isFallback, setIsFallback] = useState(false);

  useEffect(() => {
    setIsLoading(true);
    api.getAuditLog(role, { eventType, limit: 50 }).then((result) => {
      setEvents(result.data.events);
      setIsFallback(result.isFallback);
      setIsLoading(false);
    });
  }, [role, eventType]);

  return (
    <AppShell title="Audit Log" isFallback={isFallback}>
      <Card
        title="Access & Activity History"
        subtitle="Every sensitive read/write in this system is logged - a capability the legacy app never had."
        actions={
          <select
            value={eventType}
            onChange={(e) => setEventType(e.target.value)}
            className="rounded-lg border border-base-600/60 bg-base-800/60 px-3 py-2 text-xs text-slate-200 focus:border-accent-blue focus:outline-none"
          >
            {EVENT_TYPES.map((t) => (
              <option key={t || "all"} value={t}>{t || "All event types"}</option>
            ))}
          </select>
        }
      >
        {isLoading ? <Skeleton className="h-96 w-full" /> : <AuditLogTable events={events} />}
      </Card>
    </AppShell>
  );
}
