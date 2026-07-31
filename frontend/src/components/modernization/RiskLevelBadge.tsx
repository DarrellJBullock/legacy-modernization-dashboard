import { StatusPill } from "../ui/StatusPill";

export function RiskLevelBadge({ level }: { level: string }) {
  return <StatusPill value={level} kind="risk" />;
}
