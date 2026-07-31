import { useEffect, useState } from "react";
import { AppShell } from "../components/ui/AppShell";
import { Card } from "../components/ui/Card";
import { Skeleton } from "../components/ui/Skeleton";
import { LegacyModernComparison } from "../components/modernization/LegacyModernComparison";
import { FeatureParityMatrix } from "../components/modernization/FeatureParityMatrix";
import { api, type FeatureParityItem } from "../lib/api";
import { useRole } from "../hooks/useRole";

export default function LegacyCompare() {
  const { role } = useRole();
  const [items, setItems] = useState<FeatureParityItem[]>([]);
  const [summary, setSummary] = useState<Record<string, number>>({});
  const [isLoading, setIsLoading] = useState(true);
  const [isFallback, setIsFallback] = useState(false);

  useEffect(() => {
    setIsLoading(true);
    api.getFeatureParity(role).then((result) => {
      setItems(result.data.items);
      setSummary(result.data.summary);
      setIsFallback(result.isFallback);
      setIsLoading(false);
    });
  }, [role]);

  return (
    <AppShell title="Legacy vs Modern" isFallback={isFallback}>
      <Card
        title="Before &amp; After Workflow"
        subtitle="Every legacy CFML screen has a modern React replacement built on the same service layer."
      >
        <p className="text-sm text-slate-400">
          The legacy screens under <code className="font-mono text-accent-teal">backend/legacy/*.cfm</code> remain fully
          functional - they call the exact same <code className="font-mono text-accent-teal">services/*.cfc</code> business
          logic as the modern <code className="font-mono text-accent-teal">/api/*</code> endpoints powering this dashboard.
          Nothing was rewritten twice; only the presentation layer and access boundary changed.
        </p>
      </Card>

      <LegacyModernComparison />

      <Card title="Feature Parity Matrix" subtitle={`${summary.parity ?? 0} at parity · ${summary.improved ?? 0} improved · ${summary.gap ?? 0} gaps · ${summary.planned ?? 0} planned`}>
        {isLoading ? <Skeleton className="h-72 w-full" /> : <FeatureParityMatrix items={items} />}
      </Card>
    </AppShell>
  );
}
