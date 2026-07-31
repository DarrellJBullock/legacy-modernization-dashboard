/**
 * Bundled fallback data used only when the local CFML API is unreachable
 * (e.g. Docker Compose isn't running yet). Every place this data surfaces
 * in the UI must show a "Fallback mode" indicator - see components/ui/Badge
 * usage in AppShell - so it's never mistaken for live data.
 */
import type {
  AcmeUser,
  ApiEndpoint,
  Approval,
  AuditEvent,
  DashboardSummary,
  FeatureParityItem,
  MigrationItem,
  TechnicalDebtItem,
  Ticket,
  TicketDetail
} from "./api";

const now = () => new Date().toISOString();
const hoursAgo = (h: number) => new Date(Date.now() - h * 3600_000).toISOString();

const mockUsers: AcmeUser[] = [
  { id: 1, fullName: "Dana Whitfield", email: "dana.whitfield@acmeops.demo", roleId: 1, roleName: "Admin", departmentId: 1, departmentName: "IT Operations", isActive: true, createdAt: hoursAgo(2000) },
  { id: 2, fullName: "Marcus Ellery", email: "marcus.ellery@acmeops.demo", roleId: 2, roleName: "Engineering Manager", departmentId: 2, departmentName: "Engineering", isActive: true, createdAt: hoursAgo(1900) },
  { id: 3, fullName: "Priya Natarajan", email: "priya.natarajan@acmeops.demo", roleId: 3, roleName: "Legacy Maintainer", departmentId: 2, departmentName: "Engineering", isActive: true, createdAt: hoursAgo(1800) },
  { id: 4, fullName: "Sofia Reyes", email: "sofia.reyes@acmeops.demo", roleId: 4, roleName: "Modernization Lead", departmentId: 2, departmentName: "Engineering", isActive: true, createdAt: hoursAgo(1700) },
  { id: 5, fullName: "Jordan Lake", email: "jordan.lake@acmeops.demo", roleId: 5, roleName: "Support Agent", departmentId: 5, departmentName: "Customer Support", isActive: true, createdAt: hoursAgo(1600) },
  { id: 6, fullName: "Ines Kowalski", email: "ines.kowalski@acmeops.demo", roleId: 6, roleName: "Auditor", departmentId: 3, departmentName: "Finance", isActive: true, createdAt: hoursAgo(1500) }
];

const mockTickets: Ticket[] = Array.from({ length: 12 }).map((_, i) => {
  const statuses = ["New", "Open", "In Review", "Waiting on Approval", "Resolved", "Closed"];
  const priorities = ["Low", "Medium", "High", "Critical"];
  const subjects = [
    "VPN access request", "Password reset for legacy admin console", "New laptop provisioning",
    "Approval needed for vendor invoice", "Expense report discrepancy", "Onboarding checklist for new hire",
    "Report export failing on reports.cfm", "Ticket queue running slow", "Access request for finance dashboard",
    "Legacy users.cfm showing stale data", "SLA breach investigation", "Migration blocker on approvals workflow"
  ];
  return {
    id: i + 1,
    ticketNumber: `ACM-${String(i + 1).padStart(4, "0")}`,
    subject: subjects[i % subjects.length],
    description: "Synthetic internal request generated for demo purposes (fallback mode).",
    status: statuses[i % statuses.length],
    priority: priorities[i % priorities.length],
    departmentId: (i % 5) + 1,
    departmentName: ["IT Operations", "Engineering", "Finance", "Human Resources", "Customer Support"][i % 5],
    requestedById: (i % 6) + 1,
    requestedByName: mockUsers[i % 6].fullName,
    assignedToId: ((i + 2) % 6) + 1,
    assignedToName: mockUsers[(i + 2) % 6].fullName,
    slaDueAt: hoursAgo(-24),
    slaBreached: i % 7 === 0,
    legacySourceScreen: "legacy/tickets.cfm",
    createdAt: hoursAgo(60 - i),
    updatedAt: hoursAgo(10 - (i % 5))
  };
});

const mockApprovals: Approval[] = Array.from({ length: 6 }).map((_, i) => ({
  id: i + 1,
  ticketId: i + 1,
  ticketSubject: mockTickets[i].subject,
  requestedById: mockUsers[i % 6].id,
  requestedByName: mockUsers[i % 6].fullName,
  approverId: mockUsers[(i + 3) % 6].id,
  approverName: mockUsers[(i + 3) % 6].fullName,
  decision: (["Pending", "Approved", "Rejected"] as const)[i % 3],
  decisionNotes: i % 3 === 1 ? "Approved - within budget and policy." : i % 3 === 2 ? "Rejected - needs sign-off." : "",
  decidedAt: i % 3 === 0 ? "" : hoursAgo(i + 2),
  createdAt: hoursAgo(i + 20)
}));

const mockMigrationItems: MigrationItem[] = [
  { id: 1, screenName: "Ticket Queue", legacyPath: "legacy/tickets.cfm", modernRoute: "/tickets", status: "Completed", riskLevel: "Low", ownerName: "Sofia Reyes", targetDate: "2026-02-01", percentComplete: 100, notes: "Fully migrated.", updatedAt: now() },
  { id: 2, screenName: "Approvals Workflow", legacyPath: "legacy/approvals.cfm", modernRoute: "/approvals", status: "Ready for Review", riskLevel: "Medium", ownerName: "Sofia Reyes", targetDate: "2026-08-15", percentComplete: 85, notes: "In review.", updatedAt: now() },
  { id: 3, screenName: "User Directory", legacyPath: "legacy/users.cfm", modernRoute: "/users", status: "In Progress", riskLevel: "Medium", ownerName: "Priya Natarajan", targetDate: "2026-09-01", percentComplete: 60, notes: "Access summary pending.", updatedAt: now() },
  { id: 4, screenName: "Reports", legacyPath: "legacy/reports.cfm", modernRoute: "/tech-debt", status: "In Progress", riskLevel: "High", ownerName: "Priya Natarajan", targetDate: "2026-09-30", percentComplete: 40, notes: "Export extraction in progress.", updatedAt: now() },
  { id: 5, screenName: "Role-Based Access", legacyPath: "legacy/users.cfm", modernRoute: "app-wide", status: "In Progress", riskLevel: "High", ownerName: "Priya Natarajan", targetDate: "2026-10-01", percentComplete: 45, notes: "High migration risk.", updatedAt: now() },
  { id: 6, screenName: "Vendor Invoice Approval", legacyPath: "legacy/approvals.cfm", modernRoute: "/approvals", status: "Blocked", riskLevel: "High", ownerName: "Jordan Lake", targetDate: "2026-09-10", percentComplete: 20, notes: "Blocked on finance sign-off.", updatedAt: now() },
  { id: 7, screenName: "Legacy Export Jobs", legacyPath: "legacy/reports.cfm", modernRoute: "/api-explorer", status: "Blocked", riskLevel: "Critical", ownerName: "Priya Natarajan", targetDate: "2026-09-20", percentComplete: 15, notes: "Tightly coupled export logic.", updatedAt: now() },
  { id: 8, screenName: "User Session Handling", legacyPath: "Application.cfc", modernRoute: "app-wide (auth)", status: "Not Started", riskLevel: "Critical", ownerName: "Dana Whitfield", targetDate: "2026-12-01", percentComplete: 5, notes: "Needs token-based replacement.", updatedAt: now() },
  { id: 9, screenName: "Audit Trail", legacyPath: "n/a (new capability)", modernRoute: "/audit-log", status: "Completed", riskLevel: "Low", ownerName: "Ines Kowalski", targetDate: "2026-01-15", percentComplete: 100, notes: "New capability.", updatedAt: now() },
  { id: 10, screenName: "API Explorer", legacyPath: "n/a (new capability)", modernRoute: "/api-explorer", status: "Ready for Review", riskLevel: "Low", ownerName: "Marcus Ellery", targetDate: "2026-08-05", percentComplete: 90, notes: "Sample responses being finalized.", updatedAt: now() }
];

const mockFeatureParity: FeatureParityItem[] = [
  { id: 1, featureName: "View ticket queue", legacyScreen: "legacy/tickets.cfm", modernScreen: "/tickets", legacySupported: true, modernSupported: true, parityStatus: "Parity", notes: "Same data, modern table." },
  { id: 2, featureName: "Search tickets", legacyScreen: "legacy/tickets.cfm", modernScreen: "/tickets", legacySupported: false, modernSupported: true, parityStatus: "Improved", notes: "Legacy required a full postback." },
  { id: 3, featureName: "Approval audit trail", legacyScreen: "legacy/approvals.cfm", modernScreen: "/approvals", legacySupported: false, modernSupported: true, parityStatus: "Improved", notes: "Legacy had no structured history." },
  { id: 4, featureName: "Access summary per user", legacyScreen: "legacy/users.cfm", modernScreen: "/users", legacySupported: false, modernSupported: false, parityStatus: "Planned", notes: "Scoped for a future release." },
  { id: 5, featureName: "Export tickets to CSV", legacyScreen: "legacy/reports.cfm", modernScreen: "/api-explorer", legacySupported: true, modernSupported: false, parityStatus: "Gap", notes: "Legacy export still authoritative." },
  { id: 6, featureName: "Dashboard KPI summary", legacyScreen: "n/a", modernScreen: "/", legacySupported: false, modernSupported: true, parityStatus: "Improved", notes: "New capability." },
  { id: 7, featureName: "Role-based view restriction", legacyScreen: "legacy/users.cfm", modernScreen: "app-wide", legacySupported: false, modernSupported: true, parityStatus: "Improved", notes: "Legacy pages had no role gating." },
  { id: 8, featureName: "Mobile-responsive layout", legacyScreen: "legacy/tickets.cfm", modernScreen: "app-wide", legacySupported: false, modernSupported: true, parityStatus: "Improved", notes: "Legacy tables are unusable on mobile." }
];

const mockTechnicalDebt: TechnicalDebtItem[] = [
  { id: 1, title: "No API boundary for legacy screens", area: "Architecture", severity: "Critical", businessImpact: "Blocks frontend modernization.", recommendation: "Extract REST-style CFC endpoints per domain.", estimatedEffortDays: 8, refactorPriority: 1, createdAt: now() },
  { id: 2, title: "Session-based auth only", area: "Security", severity: "Critical", businessImpact: "No token-based auth for external clients.", recommendation: "Introduce JWT/OAuth-compatible auth layer.", estimatedEffortDays: 6, refactorPriority: 1, createdAt: now() },
  { id: 3, title: "Business logic embedded in .cfm templates", area: "Maintainability", severity: "High", businessImpact: "Bug fixes touch logic and presentation together.", recommendation: "Continue extracting logic into services/*.cfc.", estimatedEffortDays: 5, refactorPriority: 2, createdAt: now() },
  { id: 4, title: "Hand-rolled SQL string concatenation", area: "Security", severity: "Critical", businessImpact: "Risk of SQL injection in legacy report queries.", recommendation: "Migrate to parameterized queryExecute() calls.", estimatedEffortDays: 4, refactorPriority: 1, createdAt: now() },
  { id: 5, title: "No automated test coverage on legacy pages", area: "Quality", severity: "High", businessImpact: "Regressions are hard to catch early.", recommendation: "Add TestBox coverage for services.", estimatedEffortDays: 5, refactorPriority: 2, createdAt: now() },
  { id: 6, title: "No role-based UI gating in legacy app", area: "Security", severity: "High", businessImpact: "Any session can reach any legacy screen.", recommendation: "RoleService enforces per-route checks in React.", estimatedEffortDays: 4, refactorPriority: 2, createdAt: now() }
];

const mockEndpoints: ApiEndpoint[] = [
  { id: 1, method: "GET", path: "/api/health", description: "Service health check.", legacySource: "n/a", modernReplacement: "health.cfc", sampleResponse: { status: "ok" } },
  { id: 2, method: "GET", path: "/api/dashboard", description: "Aggregated KPIs.", legacySource: "legacy/reports.cfm", modernReplacement: "dashboard.cfc", sampleResponse: { openTickets: 18 } },
  { id: 3, method: "GET", path: "/api/tickets", description: "List tickets.", legacySource: "legacy/tickets.cfm", modernReplacement: "tickets.cfc", sampleResponse: { tickets: [] } },
  { id: 4, method: "POST", path: "/api/tickets/{id}/status", description: "Update ticket status.", legacySource: "legacy/ticketDetail.cfm", modernReplacement: "tickets.cfc", sampleResponse: { id: 1, status: "Resolved" } },
  { id: 5, method: "GET", path: "/api/approvals", description: "List approvals.", legacySource: "legacy/approvals.cfm", modernReplacement: "approvals.cfc", sampleResponse: { approvals: [] } },
  { id: 6, method: "GET", path: "/api/migration", description: "List migration items.", legacySource: "n/a (new capability)", modernReplacement: "migration.cfc", sampleResponse: { items: [] } },
  { id: 7, method: "GET", path: "/api/feature-parity", description: "Legacy vs modern comparison.", legacySource: "n/a (new capability)", modernReplacement: "featureParity.cfc", sampleResponse: { items: [] } },
  { id: 8, method: "GET", path: "/api/technical-debt", description: "Technical debt register.", legacySource: "n/a (new capability)", modernReplacement: "technicalDebt.cfc", sampleResponse: { items: [] } }
];

const mockAuditEvents: AuditEvent[] = Array.from({ length: 10 }).map((_, i) => ({
  id: i + 1,
  eventType: ["TICKET_VIEWED", "TICKET_UPDATED", "APPROVAL_CHANGED", "LEGACY_PAGE_VIEWED", "MODERN_PAGE_VIEWED", "API_ENDPOINT_CALLED", "EXPORT_CREATED", "MIGRATION_STATUS_CHANGED"][i % 8],
  userId: mockUsers[i % 6].id,
  userName: mockUsers[i % 6].fullName,
  roleName: mockUsers[i % 6].roleName,
  resourceType: "ticket",
  resourceId: String((i % 12) + 1),
  status: i % 9 === 0 ? "FAILURE" : "SUCCESS",
  detail: `Synthetic audit event #${i + 1} (fallback mode).`,
  createdAt: hoursAgo(i)
}));

const mockDashboard: DashboardSummary = {
  openTickets: 8,
  breachedTickets: 2,
  openCriticalTickets: 1,
  totalTickets: mockTickets.length,
  slaCompliancePct: 92.5,
  avgResolutionHours: 7.4,
  migrationProgress: {
    totalItems: mockMigrationItems.length,
    completedItems: 3,
    blockedItems: 2,
    inProgressItems: 3,
    notStartedItems: 1,
    readyForReviewItems: 2,
    avgPercentComplete: 56,
    completedPct: 30
  },
  legacyRiskScore: { legacyRiskScore: 62.5, criticalCount: 2, highCount: 3, mediumCount: 2, lowCount: 1 },
  technicalDebtScore: 71.2,
  technicalDebtEffortDays: 32,
  featureParitySummary: { parity: 1, improved: 5, gap: 1, planned: 1 },
  recentAuditEvents: mockAuditEvents.slice(0, 6)
};

function ticketToDetail(t: Ticket): TicketDetail {
  return {
    ...t,
    comments: [
      { id: 1, authorId: 2, authorName: "Marcus Ellery", body: "Looked into this - reproduced on the legacy screen. (fallback mode)", createdAt: hoursAgo(5) },
      { id: 2, authorId: 4, authorName: "Sofia Reyes", body: "Good candidate to track on the migration tracker.", createdAt: hoursAgo(2) }
    ],
    approval: { id: 1, decision: "Pending", decisionNotes: "", decidedAt: "" }
  };
}

export function getMockData(path: string): unknown {
  const clean = path.split("?")[0];

  if (clean === "/dashboard") return mockDashboard;

  if (clean === "/tickets") return { tickets: mockTickets, count: mockTickets.length };
  const ticketDetailMatch = clean.match(/^\/tickets\/(\d+)$/);
  if (ticketDetailMatch) {
    const found = mockTickets.find((t) => t.id === Number(ticketDetailMatch[1])) ?? mockTickets[0];
    return ticketToDetail(found);
  }
  const ticketStatusMatch = clean.match(/^\/tickets\/(\d+)\/status$/);
  if (ticketStatusMatch) {
    const found = mockTickets.find((t) => t.id === Number(ticketStatusMatch[1])) ?? mockTickets[0];
    return found;
  }

  if (clean === "/approvals") return { approvals: mockApprovals, count: mockApprovals.length };
  const approvalDecisionMatch = clean.match(/^\/approvals\/(\d+)\/decision$/);
  if (approvalDecisionMatch) {
    const found = mockApprovals.find((a) => a.id === Number(approvalDecisionMatch[1])) ?? mockApprovals[0];
    return found;
  }

  if (clean === "/users") {
    return {
      users: mockUsers,
      roles: [
        { id: 1, name: "Admin", description: "Full access." },
        { id: 2, name: "Engineering Manager", description: "Dashboards and reporting." },
        { id: 3, name: "Legacy Maintainer", description: "Legacy screens and backend." },
        { id: 4, name: "Modernization Lead", description: "Migration tracker and roadmap." },
        { id: 5, name: "Support Agent", description: "Tickets and approvals." },
        { id: 6, name: "Auditor", description: "Audit logs only." },
        { id: 7, name: "Read Only", description: "Summary dashboards only." }
      ]
    };
  }

  if (clean === "/migration") {
    return {
      items: mockMigrationItems,
      count: mockMigrationItems.length,
      progress: mockDashboard.migrationProgress,
      legacyRiskScore: mockDashboard.legacyRiskScore
    };
  }
  const migrationStatusMatch = clean.match(/^\/migration\/(\d+)\/status$/);
  if (migrationStatusMatch) {
    const found = mockMigrationItems.find((m) => m.id === Number(migrationStatusMatch[1])) ?? mockMigrationItems[0];
    return found;
  }

  if (clean === "/feature-parity") {
    return {
      items: mockFeatureParity,
      count: mockFeatureParity.length,
      summary: { parity: 1, improved: 5, gap: 1, planned: 1, total: mockFeatureParity.length }
    };
  }

  if (clean === "/technical-debt") {
    return {
      items: mockTechnicalDebt,
      count: mockTechnicalDebt.length,
      technicalDebtScore: 71.2,
      totalEstimatedEffortDays: 32
    };
  }

  if (clean === "/audit") return { events: mockAuditEvents, count: mockAuditEvents.length };

  if (clean === "/endpoints") return { endpoints: mockEndpoints, count: mockEndpoints.length };

  if (clean === "/export") {
    return { exportType: "tickets", generatedAt: now(), rowCount: mockTickets.length, csv: "ticket_number,subject\n(fallback mode - no live export)" };
  }

  return {};
}
