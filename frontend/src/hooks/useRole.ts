import React, { createContext, useContext, useMemo, useState } from "react";
import { DEMO_ROLE_STORAGE_KEY, ROLE_NAMES, canAccess, type ModuleName, type RoleName } from "../lib/roles";

interface RoleContextValue {
  role: RoleName;
  setRole: (role: RoleName) => void;
  canAccess: (moduleName: ModuleName) => boolean;
}

const RoleContext = createContext<RoleContextValue | null>(null);

function getInitialRole(): RoleName {
  if (typeof window === "undefined") return "Admin";
  const stored = window.localStorage.getItem(DEMO_ROLE_STORAGE_KEY);
  return (ROLE_NAMES as readonly string[]).includes(stored ?? "") ? (stored as RoleName) : "Admin";
}

export function RoleProvider({ children }: { children: React.ReactNode }) {
  const [role, setRoleState] = useState<RoleName>(getInitialRole);

  const setRole = (next: RoleName) => {
    setRoleState(next);
    window.localStorage.setItem(DEMO_ROLE_STORAGE_KEY, next);
  };

  const value = useMemo<RoleContextValue>(
    () => ({ role, setRole, canAccess: (moduleName: ModuleName) => canAccess(role, moduleName) }),
    [role]
  );

  return React.createElement(RoleContext.Provider, { value }, children);
}

export function useRole(): RoleContextValue {
  const ctx = useContext(RoleContext);
  if (!ctx) throw new Error("useRole must be used within a RoleProvider");
  return ctx;
}
