import { AppShell } from "../components/ui/AppShell";
import { SkeletonGrid } from "../components/ui/Skeleton";
import { KpiGrid } from "../components/dashboard/KpiGrid";
import { SlaSummary } from "../components/dashboard/SlaSummary";
import { MigrationSnapshot } from "../components/dashboard/MigrationSnapshot";
import { LegacyRiskCard } from "../components/dashboard/LegacyRiskCard";
import { RecentAuditEvents } from "../components/dashboard/RecentAuditEvents";
import { useDashboard } from "../hooks/useDashboard";

export default function Dashboard() {
  const { data, isLoading, isFallback } = useDashboard();

  return (
    <AppShell title="Modernization Command Center" isFallback={isFallback}>
      {isLoading || !data ? (
        <SkeletonGrid count={4} />
      ) : (
        <>
          <KpiGrid data={data} />
          <div className="grid grid-cols-1 gap-6 lg:grid-cols-3">
            <SlaSummary data={data} />
            <MigrationSnapshot data={data} />
            <LegacyRiskCard data={data} />
          </div>
          <RecentAuditEvents events={data.recentAuditEvents} />
        </>
      )}
    </AppShell>
  );
}
