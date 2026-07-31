import { useEffect, useState } from "react";
import { api, type DashboardSummary } from "../lib/api";
import { useRole } from "./useRole";

interface UseDashboardResult {
  data: DashboardSummary | null;
  isLoading: boolean;
  isFallback: boolean;
  error: string | null;
  refetch: () => void;
}

export function useDashboard(): UseDashboardResult {
  const { role } = useRole();
  const [data, setData] = useState<DashboardSummary | null>(null);
  const [isLoading, setIsLoading] = useState(true);
  const [isFallback, setIsFallback] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [refreshKey, setRefreshKey] = useState(0);

  useEffect(() => {
    let cancelled = false;
    setIsLoading(true);
    setError(null);

    api
      .getDashboard(role)
      .then((result) => {
        if (cancelled) return;
        setData(result.data);
        setIsFallback(result.isFallback);
      })
      .catch((e: unknown) => {
        if (cancelled) return;
        setError(e instanceof Error ? e.message : "Failed to load dashboard.");
      })
      .finally(() => {
        if (!cancelled) setIsLoading(false);
      });

    return () => {
      cancelled = true;
    };
  }, [role, refreshKey]);

  return { data, isLoading, isFallback, error, refetch: () => setRefreshKey((k) => k + 1) };
}
