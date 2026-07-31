export function formatDateTime(iso: string): string {
  if (!iso) return "-";
  const d = new Date(iso);
  if (Number.isNaN(d.getTime())) return iso;
  return d.toLocaleString(undefined, {
    year: "numeric",
    month: "short",
    day: "numeric",
    hour: "2-digit",
    minute: "2-digit"
  });
}

export function formatDate(iso: string): string {
  if (!iso) return "-";
  const d = new Date(iso);
  if (Number.isNaN(d.getTime())) return iso;
  return d.toLocaleDateString(undefined, { year: "numeric", month: "short", day: "numeric" });
}

export function formatRelativeTime(iso: string): string {
  if (!iso) return "-";
  const d = new Date(iso);
  if (Number.isNaN(d.getTime())) return iso;
  const diffMs = d.getTime() - Date.now();
  const diffMinutes = Math.round(diffMs / 60000);
  const rtf = new Intl.RelativeTimeFormat(undefined, { numeric: "auto" });

  if (Math.abs(diffMinutes) < 60) return rtf.format(diffMinutes, "minute");
  const diffHours = Math.round(diffMinutes / 60);
  if (Math.abs(diffHours) < 24) return rtf.format(diffHours, "hour");
  const diffDays = Math.round(diffHours / 24);
  return rtf.format(diffDays, "day");
}

export function formatPercent(value: number): string {
  return `${Math.round(value)}%`;
}

const STATUS_COLORS: Record<string, string> = {
  New: "bg-slate-500/15 text-slate-300 border-slate-500/30",
  Open: "bg-accent-blue/15 text-accent-blue border-accent-blue/30",
  "In Review": "bg-accent-purple/15 text-accent-purple border-accent-purple/30",
  "Waiting on Approval": "bg-amber-500/15 text-amber-400 border-amber-500/30",
  Resolved: "bg-accent-teal/15 text-accent-teal border-accent-teal/30",
  Closed: "bg-slate-600/20 text-slate-400 border-slate-600/30",
  Pending: "bg-amber-500/15 text-amber-400 border-amber-500/30",
  Approved: "bg-accent-teal/15 text-accent-teal border-accent-teal/30",
  Rejected: "bg-rose-500/15 text-rose-400 border-rose-500/30",
  "Not Started": "bg-slate-500/15 text-slate-300 border-slate-500/30",
  "In Progress": "bg-accent-blue/15 text-accent-blue border-accent-blue/30",
  Blocked: "bg-rose-500/15 text-rose-400 border-rose-500/30",
  "Ready for Review": "bg-accent-purple/15 text-accent-purple border-accent-purple/30",
  Completed: "bg-accent-teal/15 text-accent-teal border-accent-teal/30"
};

export function statusColorClasses(status: string): string {
  return STATUS_COLORS[status] ?? "bg-slate-500/15 text-slate-300 border-slate-500/30";
}

const PRIORITY_COLORS: Record<string, string> = {
  Low: "bg-slate-500/15 text-slate-300 border-slate-500/30",
  Medium: "bg-accent-blue/15 text-accent-blue border-accent-blue/30",
  High: "bg-amber-500/15 text-amber-400 border-amber-500/30",
  Critical: "bg-rose-500/15 text-rose-400 border-rose-500/30"
};

export function priorityColorClasses(priority: string): string {
  return PRIORITY_COLORS[priority] ?? "bg-slate-500/15 text-slate-300 border-slate-500/30";
}

const RISK_COLORS: Record<string, string> = {
  Low: "bg-accent-teal/15 text-accent-teal border-accent-teal/30",
  Medium: "bg-accent-blue/15 text-accent-blue border-accent-blue/30",
  High: "bg-amber-500/15 text-amber-400 border-amber-500/30",
  Critical: "bg-rose-500/15 text-rose-400 border-rose-500/30"
};

export function riskColorClasses(risk: string): string {
  return RISK_COLORS[risk] ?? "bg-slate-500/15 text-slate-300 border-slate-500/30";
}

const PARITY_COLORS: Record<string, string> = {
  Parity: "bg-accent-blue/15 text-accent-blue border-accent-blue/30",
  Improved: "bg-accent-teal/15 text-accent-teal border-accent-teal/30",
  Gap: "bg-rose-500/15 text-rose-400 border-rose-500/30",
  Planned: "bg-amber-500/15 text-amber-400 border-amber-500/30"
};

export function parityColorClasses(status: string): string {
  return PARITY_COLORS[status] ?? "bg-slate-500/15 text-slate-300 border-slate-500/30";
}
