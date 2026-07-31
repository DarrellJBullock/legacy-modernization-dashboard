import { clsx } from "clsx";
import { parityColorClasses, priorityColorClasses, riskColorClasses, statusColorClasses } from "../../lib/formatters";

interface StatusPillProps {
  value: string;
  kind?: "status" | "priority" | "risk" | "parity";
  className?: string;
}

export function StatusPill({ value, kind = "status", className }: StatusPillProps) {
  const colorFn = { status: statusColorClasses, priority: priorityColorClasses, risk: riskColorClasses, parity: parityColorClasses }[kind];

  return (
    <span className={clsx("inline-flex items-center rounded-full border px-2.5 py-0.5 text-xs font-semibold whitespace-nowrap", colorFn(value), className)}>
      {value}
    </span>
  );
}
