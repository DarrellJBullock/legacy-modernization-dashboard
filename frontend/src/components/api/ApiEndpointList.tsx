import { useState } from "react";
import { clsx } from "clsx";
import { ChevronDown } from "lucide-react";
import { Badge } from "../ui/Badge";
import { ApiResponsePreview } from "./ApiResponsePreview";
import type { ApiEndpoint } from "../../lib/api";

const METHOD_COLORS: Record<string, string> = {
  GET: "bg-accent-blue/15 text-accent-blue border-accent-blue/30",
  POST: "bg-accent-teal/15 text-accent-teal border-accent-teal/30"
};

export function ApiEndpointList({ endpoints }: { endpoints: ApiEndpoint[] }) {
  const [expandedId, setExpandedId] = useState<number | null>(endpoints[0]?.id ?? null);

  return (
    <div className="space-y-3">
      {endpoints.map((ep) => {
        const isOpen = expandedId === ep.id;
        return (
          <div key={ep.id} className="glass-panel overflow-hidden">
            <button
              onClick={() => setExpandedId(isOpen ? null : ep.id)}
              className="flex w-full items-center justify-between gap-3 px-5 py-4 text-left"
              aria-expanded={isOpen}
            >
              <div className="flex min-w-0 items-center gap-3">
                <span className={clsx("shrink-0 rounded-md border px-2 py-1 font-mono text-[11px] font-bold", METHOD_COLORS[ep.method])}>
                  {ep.method}
                </span>
                <span className="truncate font-mono text-sm text-slate-200">{ep.path}</span>
              </div>
              <ChevronDown size={16} className={clsx("shrink-0 text-slate-500 transition-transform", isOpen && "rotate-180")} />
            </button>

            {isOpen && (
              <div className="border-t border-base-700/50 px-5 py-4 space-y-3">
                <p className="text-sm text-slate-400">{ep.description}</p>
                <div className="flex flex-wrap gap-2 text-xs">
                  <Badge>Legacy source: {ep.legacySource}</Badge>
                  <Badge>Modern: {ep.modernReplacement}</Badge>
                </div>
                <div>
                  <p className="mb-1.5 text-[11px] font-semibold uppercase tracking-wider text-slate-500">Sample response</p>
                  <ApiResponsePreview sampleResponse={ep.sampleResponse} />
                </div>
              </div>
            )}
          </div>
        );
      })}
    </div>
  );
}
