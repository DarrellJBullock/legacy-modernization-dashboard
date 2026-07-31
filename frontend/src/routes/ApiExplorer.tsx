import { useEffect, useState } from "react";
import { AppShell } from "../components/ui/AppShell";
import { Skeleton } from "../components/ui/Skeleton";
import { ApiEndpointList } from "../components/api/ApiEndpointList";
import { api, type ApiEndpoint } from "../lib/api";
import { useRole } from "../hooks/useRole";

export default function ApiExplorer() {
  const { role } = useRole();
  const [endpoints, setEndpoints] = useState<ApiEndpoint[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [isFallback, setIsFallback] = useState(false);

  useEffect(() => {
    setIsLoading(true);
    api.getEndpoints(role).then((result) => {
      setEndpoints(result.data.endpoints);
      setIsFallback(result.isFallback);
      setIsLoading(false);
    });
  }, [role]);

  return (
    <AppShell title="API Explorer" isFallback={isFallback}>
      <p className="text-sm text-slate-400">
        Every endpoint below is backed by a CFC under <code className="font-mono text-accent-teal">backend/api/</code>,
        which in turn calls into <code className="font-mono text-accent-teal">backend/services/</code>. Expand a row to
        see its description, legacy source, and a sample response payload.
      </p>
      {isLoading ? <Skeleton className="h-96 w-full" /> : <ApiEndpointList endpoints={endpoints} />}
    </AppShell>
  );
}
