import type { ReactNode } from "react";
import { Navigate, Route, Routes } from "react-router-dom";
import { RoleProvider, useRole } from "./hooks/useRole";
import type { ModuleName } from "./lib/roles";
import { AppShell } from "./components/ui/AppShell";
import { ShieldAlert } from "lucide-react";

import Dashboard from "./routes/Dashboard";
import Tickets from "./routes/Tickets";
import TicketDetail from "./routes/TicketDetail";
import Approvals from "./routes/Approvals";
import Users from "./routes/Users";
import LegacyCompare from "./routes/LegacyCompare";
import MigrationTracker from "./routes/MigrationTracker";
import TechDebt from "./routes/TechDebt";
import AuditLog from "./routes/AuditLog";
import ApiExplorer from "./routes/ApiExplorer";
import About from "./routes/About";

function RestrictedNotice({ moduleName }: { moduleName: ModuleName }) {
  return (
    <AppShell title="Access Restricted">
      <div className="flex flex-col items-center justify-center gap-3 rounded-xl border border-dashed border-base-600/60 py-20 text-center">
        <ShieldAlert size={32} className="text-amber-400" />
        <p className="text-sm font-medium text-slate-200">Your current demo role can't access "{moduleName}"</p>
        <p className="max-w-sm text-xs text-slate-500">
          Switch roles from the top-right role switcher to explore other parts of the dashboard. This mirrors the same
          check enforced server-side in RoleService.cfc.
        </p>
      </div>
    </AppShell>
  );
}

function Protected({ moduleName, children }: { moduleName: ModuleName; children: ReactNode }) {
  const { canAccess } = useRole();
  if (!canAccess(moduleName)) return <RestrictedNotice moduleName={moduleName} />;
  return <>{children}</>;
}

function AppRoutes() {
  return (
    <Routes>
      <Route path="/" element={<Protected moduleName="dashboard"><Dashboard /></Protected>} />
      <Route path="/tickets" element={<Protected moduleName="tickets"><Tickets /></Protected>} />
      <Route path="/tickets/:id" element={<Protected moduleName="tickets"><TicketDetail /></Protected>} />
      <Route path="/approvals" element={<Protected moduleName="approvals"><Approvals /></Protected>} />
      <Route path="/users" element={<Protected moduleName="users"><Users /></Protected>} />
      <Route path="/legacy-compare" element={<Protected moduleName="legacy-compare"><LegacyCompare /></Protected>} />
      <Route path="/migration" element={<Protected moduleName="migration"><MigrationTracker /></Protected>} />
      <Route path="/tech-debt" element={<Protected moduleName="tech-debt"><TechDebt /></Protected>} />
      <Route path="/audit-log" element={<Protected moduleName="audit-log"><AuditLog /></Protected>} />
      <Route path="/api-explorer" element={<Protected moduleName="api-explorer"><ApiExplorer /></Protected>} />
      <Route path="/about" element={<About />} />
      <Route path="*" element={<Navigate to="/" replace />} />
    </Routes>
  );
}

export default function App() {
  return (
    <RoleProvider>
      <AppRoutes />
    </RoleProvider>
  );
}
