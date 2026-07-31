/**
 * Demo role-permission matrix. Mirrors backend/services/RoleService.cfc so
 * the UI hides nav items consistently with what the API will actually
 * allow - but the API re-checks independently, this is UX only.
 */
export const ROLE_NAMES = [
  "Admin",
  "Engineering Manager",
  "Legacy Maintainer",
  "Modernization Lead",
  "Support Agent",
  "Auditor",
  "Read Only"
] as const;

export type RoleName = (typeof ROLE_NAMES)[number];

export type ModuleName =
  | "dashboard"
  | "tickets"
  | "approvals"
  | "users"
  | "legacy-compare"
  | "migration"
  | "tech-debt"
  | "audit-log"
  | "api-explorer";

export const ROLE_PERMISSIONS: Record<RoleName, ModuleName[]> = {
  Admin: ["dashboard", "tickets", "approvals", "users", "legacy-compare", "migration", "tech-debt", "audit-log", "api-explorer"],
  "Engineering Manager": ["dashboard", "migration", "tech-debt", "legacy-compare", "api-explorer"],
  "Legacy Maintainer": ["dashboard", "legacy-compare", "tickets", "tech-debt"],
  "Modernization Lead": ["dashboard", "migration", "legacy-compare", "tech-debt", "api-explorer"],
  "Support Agent": ["dashboard", "tickets", "approvals"],
  Auditor: ["dashboard", "audit-log"],
  "Read Only": ["dashboard"]
};

export const ROLE_DESCRIPTIONS: Record<RoleName, string> = {
  Admin: "Full access to every module, including audit and role management.",
  "Engineering Manager": "Dashboards, risks, migration status, and reporting.",
  "Legacy Maintainer": "Legacy CFML screens and backend workflow detail.",
  "Modernization Lead": "Migration tracker, feature parity, risks, and roadmap.",
  "Support Agent": "Ticket queue and approval workflow.",
  Auditor: "Audit logs and access history only.",
  "Read Only": "Summary dashboards only, no write access."
};

export function canAccess(role: RoleName, moduleName: ModuleName): boolean {
  return ROLE_PERMISSIONS[role]?.includes(moduleName) ?? false;
}

export const DEMO_ROLE_STORAGE_KEY = "acmeops.demoRole";
