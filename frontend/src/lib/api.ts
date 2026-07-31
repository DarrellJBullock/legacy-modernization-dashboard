import { getMockData } from "./mockFallback";
import type { RoleName } from "./roles";

const API_BASE_URL = import.meta.env.VITE_API_BASE_URL || "http://localhost:8080/api";

export interface Ticket {
  id: number;
  ticketNumber: string;
  subject: string;
  description: string;
  status: string;
  priority: string;
  departmentId: number;
  departmentName: string;
  requestedById: number;
  requestedByName: string;
  assignedToId: number;
  assignedToName: string;
  slaDueAt: string;
  slaBreached: boolean;
  legacySourceScreen: string;
  createdAt: string;
  updatedAt: string;
}

export interface TicketComment {
  id: number;
  authorId: number;
  authorName: string;
  body: string;
  createdAt: string;
}

export interface TicketDetail extends Ticket {
  comments: TicketComment[];
  approval: Partial<Approval>;
}

export interface Approval {
  id: number;
  ticketId: number;
  ticketSubject: string;
  requestedById: number;
  requestedByName: string;
  approverId: number;
  approverName: string;
  decision: "Pending" | "Approved" | "Rejected";
  decisionNotes: string;
  decidedAt: string;
  createdAt: string;
}

export interface AcmeUser {
  id: number;
  fullName: string;
  email: string;
  roleId: number;
  roleName: string;
  departmentId: number;
  departmentName: string;
  isActive: boolean;
  createdAt: string;
}

export interface MigrationItem {
  id: number;
  screenName: string;
  legacyPath: string;
  modernRoute: string;
  status: string;
  riskLevel: string;
  ownerName: string;
  targetDate: string;
  percentComplete: number;
  notes: string;
  updatedAt: string;
}

export interface FeatureParityItem {
  id: number;
  featureName: string;
  legacyScreen: string;
  modernScreen: string;
  legacySupported: boolean;
  modernSupported: boolean;
  parityStatus: "Parity" | "Improved" | "Gap" | "Planned";
  notes: string;
}

export interface TechnicalDebtItem {
  id: number;
  title: string;
  area: string;
  severity: string;
  businessImpact: string;
  recommendation: string;
  estimatedEffortDays: number;
  refactorPriority: number;
  createdAt: string;
}

export interface AuditEvent {
  id: number;
  eventType: string;
  userId: number;
  userName: string;
  roleName: string;
  resourceType: string;
  resourceId: string;
  status: "SUCCESS" | "FAILURE";
  detail: string;
  createdAt: string;
}

export interface ApiEndpoint {
  id: number;
  method: string;
  path: string;
  description: string;
  legacySource: string;
  modernReplacement: string;
  sampleResponse: Record<string, unknown>;
}

export interface DashboardSummary {
  openTickets: number;
  breachedTickets: number;
  openCriticalTickets: number;
  totalTickets: number;
  slaCompliancePct: number;
  avgResolutionHours: number;
  migrationProgress: {
    totalItems: number;
    completedItems: number;
    blockedItems: number;
    inProgressItems: number;
    notStartedItems: number;
    readyForReviewItems: number;
    avgPercentComplete: number;
    completedPct: number;
  };
  legacyRiskScore: {
    legacyRiskScore: number;
    criticalCount: number;
    highCount: number;
    mediumCount: number;
    lowCount: number;
  };
  technicalDebtScore: number;
  technicalDebtEffortDays: number;
  featureParitySummary: { parity: number; improved: number; gap: number; planned: number };
  recentAuditEvents: AuditEvent[];
}

export interface ApiResult<T> {
  data: T;
  isFallback: boolean;
}

async function request<T>(path: string, role: RoleName, options: RequestInit = {}): Promise<ApiResult<T>> {
  try {
    const res = await fetch(`${API_BASE_URL}${path}`, {
      ...options,
      headers: {
        "Content-Type": "application/json",
        "X-AcmeOps-Role": role,
        "X-AcmeOps-User-Id": "1",
        ...options.headers
      }
    });
    if (!res.ok) {
      throw new Error(`API request failed with status ${res.status}`);
    }
    const data = (await res.json()) as T;
    return { data, isFallback: false };
  } catch {
    // Local API not reachable (e.g. Docker Compose isn't running). Fall back
    // to bundled mock data so the UI stays demoable, and label it clearly.
    return { data: getMockData(path) as T, isFallback: true };
  }
}

export const api = {
  getDashboard: (role: RoleName) => request<DashboardSummary>("/dashboard", role),

  getTickets: (role: RoleName, params: { status?: string; priority?: string; search?: string } = {}) => {
    const qs = new URLSearchParams(Object.entries(params).filter(([, v]) => !!v) as [string, string][]);
    const suffix = qs.toString() ? `?${qs.toString()}` : "";
    return request<{ tickets: Ticket[]; count: number }>(`/tickets${suffix}`, role);
  },

  getTicketById: (role: RoleName, id: number) => request<TicketDetail>(`/tickets/${id}`, role),

  updateTicketStatus: (role: RoleName, id: number, status: string) =>
    request<Ticket>(`/tickets/${id}/status`, role, { method: "POST", body: JSON.stringify({ status }) }),

  getApprovals: (role: RoleName, decision?: string) =>
    request<{ approvals: Approval[]; count: number }>(`/approvals${decision ? `?decision=${decision}` : ""}`, role),

  decideApproval: (role: RoleName, id: number, decision: string, notes = "") =>
    request<Approval>(`/approvals/${id}/decision`, role, { method: "POST", body: JSON.stringify({ decision, notes }) }),

  getUsers: (role: RoleName) => request<{ users: AcmeUser[]; roles: { id: number; name: string; description: string }[] }>("/users", role),

  getMigration: (role: RoleName, params: { status?: string; riskLevel?: string } = {}) => {
    const qs = new URLSearchParams(Object.entries(params).filter(([, v]) => !!v) as [string, string][]);
    const suffix = qs.toString() ? `?${qs.toString()}` : "";
    return request<{
      items: MigrationItem[];
      count: number;
      progress: DashboardSummary["migrationProgress"];
      legacyRiskScore: DashboardSummary["legacyRiskScore"];
    }>(`/migration${suffix}`, role);
  },

  updateMigrationStatus: (role: RoleName, id: number, status: string) =>
    request<MigrationItem>(`/migration/${id}/status`, role, { method: "POST", body: JSON.stringify({ status }) }),

  getFeatureParity: (role: RoleName) =>
    request<{ items: FeatureParityItem[]; count: number; summary: Record<string, number> }>("/feature-parity", role),

  getTechnicalDebt: (role: RoleName) =>
    request<{ items: TechnicalDebtItem[]; count: number; technicalDebtScore: number; totalEstimatedEffortDays: number }>(
      "/technical-debt",
      role
    ),

  getAuditLog: (role: RoleName, params: { eventType?: string; limit?: number } = {}) => {
    const qs = new URLSearchParams();
    if (params.eventType) qs.set("eventType", params.eventType);
    if (params.limit) qs.set("limit", String(params.limit));
    const suffix = qs.toString() ? `?${qs.toString()}` : "";
    return request<{ events: AuditEvent[]; count: number }>(`/audit${suffix}`, role);
  },

  getEndpoints: (role: RoleName) => request<{ endpoints: ApiEndpoint[]; count: number }>("/endpoints", role),

  createExport: (role: RoleName, type: "tickets" | "migration" | "audit") =>
    request<{ exportType: string; generatedAt: string; rowCount: number; csv: string }>("/export", role, {
      method: "POST",
      body: JSON.stringify({ type })
    })
};
