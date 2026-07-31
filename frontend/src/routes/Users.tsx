import { useEffect, useState } from "react";
import { AppShell } from "../components/ui/AppShell";
import { Skeleton } from "../components/ui/Skeleton";
import { Table, type TableColumn } from "../components/ui/Table";
import { Badge } from "../components/ui/Badge";
import { api, type AcmeUser } from "../lib/api";
import { useRole } from "../hooks/useRole";

export default function Users() {
  const { role } = useRole();
  const [users, setUsers] = useState<AcmeUser[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [isFallback, setIsFallback] = useState(false);

  useEffect(() => {
    setIsLoading(true);
    api.getUsers(role).then((result) => {
      setUsers(result.data.users);
      setIsFallback(result.isFallback);
      setIsLoading(false);
    });
  }, [role]);

  const columns: TableColumn<AcmeUser>[] = [
    {
      key: "fullName",
      header: "Name",
      render: (u) => (
        <div>
          <p className="font-medium text-slate-100">{u.fullName}</p>
          <p className="text-[11px] text-slate-500">{u.email}</p>
        </div>
      )
    },
    { key: "roleName", header: "Role", render: (u) => <Badge>{u.roleName}</Badge> },
    { key: "departmentName", header: "Department", render: (u) => <span className="text-slate-400">{u.departmentName}</span> },
    {
      key: "isActive",
      header: "Status",
      render: (u) => (
        <span className={u.isActive ? "text-accent-teal text-xs font-medium" : "text-slate-500 text-xs"}>
          {u.isActive ? "Active" : "Inactive"}
        </span>
      )
    },
    {
      key: "accessSummary",
      header: "Access Summary",
      render: (u) => <span className="text-xs text-slate-500">Gated to modules permitted for {u.roleName}</span>
    }
  ];

  return (
    <AppShell title="Users" isFallback={isFallback}>
      {isLoading ? <Skeleton className="h-96 w-full" /> : <Table columns={columns} rows={users} getRowKey={(u) => u.id} />}
    </AppShell>
  );
}
