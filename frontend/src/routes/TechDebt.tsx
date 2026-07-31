import { useEffect, useState } from "react";
import { AppShell } from "../components/ui/AppShell";
import { Card } from "../components/ui/Card";
import { Skeleton } from "../components/ui/Skeleton";
import { MetricCard } from "../components/ui/MetricCard";
import { TechnicalDebtScorecard } from "../components/modernization/TechnicalDebtScorecard";
import { AlertTriangle, Clock } from "lucide-react";
import { api, type TechnicalDebtItem } from "../lib/api";
import { useRole } from "../hooks/useRole";

export default function TechDebt() {
  const { role } = useRole();
  const [items, setItems] = useState<TechnicalDebtItem[]>([]);
  const [score, setScore] = useState(0);
  const [effortDays, setEffortDays] = useState(0);
  const [isLoading, setIsLoading] = useState(true);
  const [isFallback, setIsFallback] = useState(false);

  useEffect(() => {
    setIsLoading(true);
    api.getTechnicalDebt(role).then((result) => {
      setItems(result.data.items);
      setScore(result.data.technicalDebtScore);
      setEffortDays(result.data.totalEstimatedEffortDays);
      setIsFallback(result.isFallback);
      setIsLoading(false);
    });
  }, [role]);

  return (
    <AppShell title="Technical Debt Scorecard" isFallback={isFallback}>
      <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
        <MetricCard label="Technical Debt Score" value={String(score)} icon={AlertTriangle} accent={score >= 60 ? "rose" : "amber"} trend="Weighted by severity across the register" />
        <MetricCard label="Estimated Remaining Effort" value={`${effortDays}d`} icon={Clock} accent="blue" trend={`${items.length} open items`} />
      </div>

      <Card title="Technical Debt Register" subtitle="Severity, business impact, and modernization recommendation per item">
        {isLoading ? <Skeleton className="h-96 w-full" /> : <TechnicalDebtScorecard items={items} />}
      </Card>
    </AppShell>
  );
}
