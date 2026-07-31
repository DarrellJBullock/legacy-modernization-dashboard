import { ArrowRight } from "lucide-react";
import { Card } from "../ui/Card";

interface ComparisonRow {
  screen: string;
  legacyPath: string;
  modernRoute: string;
  legacyDescription: string;
  modernBenefits: string[];
}

const ROWS: ComparisonRow[] = [
  {
    screen: "Ticket Queue",
    legacyPath: "legacy/tickets.cfm",
    modernRoute: "/tickets",
    legacyDescription: "Server-rendered table, full-page postback for every filter, no search.",
    modernBenefits: ["Client-side search & filters", "SLA risk badges", "Instant sort, no reload"]
  },
  {
    screen: "Approvals",
    legacyPath: "legacy/approvals.cfm",
    modernRoute: "/approvals",
    legacyDescription: "Inline approve/reject forms with no decision history.",
    modernBenefits: ["Structured decision audit trail", "Approver history", "Consistent decision workflow"]
  },
  {
    screen: "User Directory",
    legacyPath: "legacy/users.cfm",
    modernRoute: "/users",
    legacyDescription: "Raw role_id column, no access summary, no role gating.",
    modernBenefits: ["Role badges", "Access summary per user", "Role-based route gating"]
  },
  {
    screen: "Reports",
    legacyPath: "legacy/reports.cfm",
    modernRoute: "/tech-debt, /",
    legacyDescription: "Static tables, CSV export tightly coupled to the template.",
    modernBenefits: ["Live KPI dashboard", "Format-agnostic ExportService", "Technical debt scorecard"]
  }
];

export function LegacyModernComparison() {
  return (
    <div className="grid grid-cols-1 gap-4">
      {ROWS.map((row) => (
        <Card key={row.screen} title={row.screen}>
          <div className="grid grid-cols-1 items-center gap-4 md:grid-cols-[1fr_auto_1fr]">
            <div className="rounded-lg border border-base-600/60 bg-base-900/40 p-4">
              <p className="mb-1 text-[11px] font-semibold uppercase tracking-wider text-slate-500">Legacy · {row.legacyPath}</p>
              <p className="text-sm text-slate-400">{row.legacyDescription}</p>
            </div>

            <ArrowRight className="mx-auto hidden text-accent-blue md:block" size={22} />

            <div className="rounded-lg border border-accent-blue/30 bg-accent-blue/5 p-4">
              <p className="mb-1 text-[11px] font-semibold uppercase tracking-wider text-accent-blue">Modern · {row.modernRoute}</p>
              <ul className="space-y-1 text-sm text-slate-300">
                {row.modernBenefits.map((b) => (
                  <li key={b} className="flex items-start gap-1.5">
                    <span className="mt-1.5 h-1 w-1 shrink-0 rounded-full bg-accent-teal" />
                    {b}
                  </li>
                ))}
              </ul>
            </div>
          </div>
        </Card>
      ))}
    </div>
  );
}
