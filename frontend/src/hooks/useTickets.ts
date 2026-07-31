import { useEffect, useState } from "react";
import { api, type Ticket } from "../lib/api";
import { useRole } from "./useRole";

interface TicketFilters {
  status?: string;
  priority?: string;
  search?: string;
}

interface UseTicketsResult {
  tickets: Ticket[];
  isLoading: boolean;
  isFallback: boolean;
  error: string | null;
  refetch: () => void;
}

export function useTickets(filters: TicketFilters = {}): UseTicketsResult {
  const { role } = useRole();
  const [tickets, setTickets] = useState<Ticket[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [isFallback, setIsFallback] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [refreshKey, setRefreshKey] = useState(0);

  useEffect(() => {
    let cancelled = false;
    setIsLoading(true);
    setError(null);

    api
      .getTickets(role, filters)
      .then((result) => {
        if (cancelled) return;
        setTickets(result.data.tickets);
        setIsFallback(result.isFallback);
      })
      .catch((e: unknown) => {
        if (cancelled) return;
        setError(e instanceof Error ? e.message : "Failed to load tickets.");
      })
      .finally(() => {
        if (!cancelled) setIsLoading(false);
      });

    return () => {
      cancelled = true;
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [role, filters.status, filters.priority, filters.search, refreshKey]);

  return { tickets, isLoading, isFallback, error, refetch: () => setRefreshKey((k) => k + 1) };
}
