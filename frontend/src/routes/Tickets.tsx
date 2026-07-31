import { Search } from "lucide-react";
import { useState } from "react";
import { AppShell } from "../components/ui/AppShell";
import { Skeleton } from "../components/ui/Skeleton";
import { TicketTable } from "../components/tickets/TicketTable";
import { useTickets } from "../hooks/useTickets";

const STATUSES = ["", "New", "Open", "In Review", "Waiting on Approval", "Resolved", "Closed"];
const PRIORITIES = ["", "Low", "Medium", "High", "Critical"];

export default function Tickets() {
  const [status, setStatus] = useState("");
  const [priority, setPriority] = useState("");
  const [search, setSearch] = useState("");
  const { tickets, isLoading, isFallback } = useTickets({ status, priority, search });

  return (
    <AppShell title="Ticket Queue" isFallback={isFallback}>
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center">
        <div className="relative flex-1 sm:max-w-xs">
          <Search size={15} className="absolute left-3 top-1/2 -translate-y-1/2 text-slate-500" />
          <input
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder="Search tickets..."
            className="w-full rounded-lg border border-base-600/60 bg-base-800/60 py-2 pl-9 pr-3 text-sm text-slate-100 placeholder:text-slate-500 focus:border-accent-blue focus:outline-none"
          />
        </div>
        <select
          value={status}
          onChange={(e) => setStatus(e.target.value)}
          className="rounded-lg border border-base-600/60 bg-base-800/60 px-3 py-2 text-sm text-slate-200 focus:border-accent-blue focus:outline-none"
        >
          {STATUSES.map((s) => (
            <option key={s || "all"} value={s}>{s || "All statuses"}</option>
          ))}
        </select>
        <select
          value={priority}
          onChange={(e) => setPriority(e.target.value)}
          className="rounded-lg border border-base-600/60 bg-base-800/60 px-3 py-2 text-sm text-slate-200 focus:border-accent-blue focus:outline-none"
        >
          {PRIORITIES.map((p) => (
            <option key={p || "all"} value={p}>{p || "All priorities"}</option>
          ))}
        </select>
      </div>

      {isLoading ? <Skeleton className="h-96 w-full" /> : <TicketTable tickets={tickets} />}
    </AppShell>
  );
}
