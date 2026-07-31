import {
  BarChart3,
  ClipboardCheck,
  Code2,
  GitCompareArrows,
  Info,
  LayoutDashboard,
  ScrollText,
  Ticket,
  Users,
  Waypoints
} from "lucide-react";
import type { ModuleName } from "../../lib/roles";

export interface NavItem {
  to: string;
  label: string;
  icon: typeof LayoutDashboard;
  module: ModuleName;
}

export const NAV_ITEMS: NavItem[] = [
  { to: "/", label: "Dashboard", icon: LayoutDashboard, module: "dashboard" },
  { to: "/tickets", label: "Tickets", icon: Ticket, module: "tickets" },
  { to: "/approvals", label: "Approvals", icon: ClipboardCheck, module: "approvals" },
  { to: "/users", label: "Users", icon: Users, module: "users" },
  { to: "/legacy-compare", label: "Legacy vs Modern", icon: GitCompareArrows, module: "legacy-compare" },
  { to: "/migration", label: "Migration Tracker", icon: Waypoints, module: "migration" },
  { to: "/tech-debt", label: "Tech Debt", icon: BarChart3, module: "tech-debt" },
  { to: "/audit-log", label: "Audit Log", icon: ScrollText, module: "audit-log" },
  { to: "/api-explorer", label: "API Explorer", icon: Code2, module: "api-explorer" }
];

export const ABOUT_ITEM: NavItem = { to: "/about", label: "About", icon: Info, module: "dashboard" };
