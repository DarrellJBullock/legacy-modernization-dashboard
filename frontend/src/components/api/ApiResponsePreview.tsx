interface ApiResponsePreviewProps {
  sampleResponse: Record<string, unknown>;
}

export function ApiResponsePreview({ sampleResponse }: ApiResponsePreviewProps) {
  return (
    <pre className="scrollbar-thin max-h-64 overflow-auto rounded-lg border border-base-600/60 bg-base-950/80 p-4 font-mono text-xs text-accent-teal">
      {JSON.stringify(sampleResponse, null, 2)}
    </pre>
  );
}
