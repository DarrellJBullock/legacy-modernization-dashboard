import { clsx } from "clsx";
import { AlertCircle, CheckCircle2 } from "lucide-react";

const EVENT_LABELS: Record<string, string> = {
  TICKET_VIEWED: "Ticket Viewed",
  TICKET_UPDATED: "Ticket Updated",
  APPROVAL_CHANGED: "Approval Changed",
  ROLE_CHANGED: "Role Changed",
  LEGACY_PAGE_VIEWED: "Legacy Page Viewed",
  MODERN_PAGE_VIEWED: "Modern Page Viewed",
  API_ENDPOINT_CALLED: "API Called",
  EXPORT_CREATED: "Export Created",
  ACCESS_DENIED: "Access Denied",
  MIGRATION_STATUS_CHANGED: "Migration Status Changed"
};

interface AuditEventBadgeProps {
  eventType: string;
  status?: "SUCCESS" | "FAILURE";
}

export function AuditEventBadge({ eventType, status = "SUCCESS" }: AuditEventBadgeProps) {
  const failed = status === "FAILURE";
  return (
    <span
      className={clsx(
        "inline-flex shrink-0 items-center gap-1.5 rounded-full border px-2.5 py-1 text-[11px] font-medium whitespace-nowrap",
        failed ? "border-rose-500/30 bg-rose-500/10 text-rose-400" : "border-base-600/60 bg-base-700/50 text-slate-300"
      )}
    >
      {failed ? <AlertCircle size={11} /> : <CheckCircle2 size={11} />}
      {EVENT_LABELS[eventType] ?? eventType}
    </span>
  );
}
