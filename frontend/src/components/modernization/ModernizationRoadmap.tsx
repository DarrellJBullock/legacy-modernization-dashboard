import { Card } from "../ui/Card";
import { Milestone } from "lucide-react";

interface RoadmapPhase {
  phase: string;
  title: string;
  status: "done" | "active" | "upcoming";
  items: string[];
}

const PHASES: RoadmapPhase[] = [
  {
    phase: "Phase 1",
    title: "API extraction",
    status: "done",
    items: ["Extract TicketService, ApprovalService, AuditService from legacy templates", "Stand up REST-style /api/* endpoints", "Add structured audit logging"]
  },
  {
    phase: "Phase 2",
    title: "Modern read surfaces",
    status: "done",
    items: ["React dashboard, tickets, and audit log screens", "Role-based access gating in the UI and API", "Migration tracker + feature parity matrix"]
  },
  {
    phase: "Phase 3",
    title: "Modern write workflows",
    status: "active",
    items: ["Approvals decision UX in production", "Export service replacing legacy CSV coupling", "User access summary view"]
  },
  {
    phase: "Phase 4",
    title: "Legacy decommission",
    status: "upcoming",
    items: ["Token-based auth to replace session-only auth", "Retire legacy/*.cfm screens once parity is 100%", "Archive legacy report templates"]
  }
];

const STATUS_STYLES: Record<RoadmapPhase["status"], string> = {
  done: "border-accent-teal/40 bg-accent-teal/10 text-accent-teal",
  active: "border-accent-blue/40 bg-accent-blue/10 text-accent-blue",
  upcoming: "border-base-600/60 bg-base-700/30 text-slate-400"
};

export function ModernizationRoadmap() {
  return (
    <Card title="Modernization Roadmap" icon={<Milestone size={16} />}>
      <ol className="relative space-y-6 border-l border-base-600/60 pl-6">
        {PHASES.map((p) => (
          <li key={p.phase} className="relative">
            <span
              className={`absolute -left-[31px] top-0.5 flex h-4 w-4 items-center justify-center rounded-full border-2 ${
                p.status === "done" ? "border-accent-teal bg-accent-teal" : p.status === "active" ? "border-accent-blue bg-accent-blue" : "border-base-500 bg-base-800"
              }`}
            />
            <div className="flex items-center gap-2">
              <span className="text-xs font-semibold uppercase tracking-wider text-slate-500">{p.phase}</span>
              <span className={`rounded-full border px-2 py-0.5 text-[10px] font-medium capitalize ${STATUS_STYLES[p.status]}`}>{p.status}</span>
            </div>
            <h4 className="mt-1 text-sm font-semibold text-slate-100">{p.title}</h4>
            <ul className="mt-2 space-y-1">
              {p.items.map((item) => (
                <li key={item} className="flex items-start gap-1.5 text-xs text-slate-400">
                  <span className="mt-1.5 h-1 w-1 shrink-0 rounded-full bg-slate-600" />
                  {item}
                </li>
              ))}
            </ul>
          </li>
        ))}
      </ol>
    </Card>
  );
}
