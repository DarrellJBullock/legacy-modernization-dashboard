import { AppShell } from "../components/ui/AppShell";
import { Card } from "../components/ui/Card";
import { ModernizationRoadmap } from "../components/modernization/ModernizationRoadmap";

export default function About() {
  return (
    <AppShell title="About This Project">
      <Card title="Project Purpose">
        <p className="text-sm text-slate-400">
          AcmeOps is a synthetic internal operations platform built to demonstrate how a real organization could
          incrementally modernize a legacy ColdFusion/CFML application into an API-driven React experience - without a
          risky full rewrite. It manages support tickets, department requests, approvals, SLA tracking, and its own
          modernization progress.
        </p>
      </Card>

      <Card title="Architecture">
        <ul className="space-y-2 text-sm text-slate-400">
          <li><strong className="text-slate-200">CFML backend</strong> (CommandBox + Lucee, Adobe ColdFusion-compatible) serving both legacy server-rendered screens and a REST-style JSON API.</li>
          <li><strong className="text-slate-200">PostgreSQL</strong> as the single source of truth, with SQL migrations, seed data, dashboard views, and indexes.</li>
          <li><strong className="text-slate-200">React + TypeScript + Tailwind</strong> frontend consuming the API, with a mock-data fallback mode when the API is unreachable.</li>
          <li><strong className="text-slate-200">Docker Compose</strong> for local development, with the CFML API and Postgres as separate services.</li>
        </ul>
      </Card>

      <Card title="Modernization Strategy">
        <p className="text-sm text-slate-400">
          Business logic lives in <code className="font-mono text-accent-teal">backend/services/*.cfc</code>, shared by
          both the legacy <code className="font-mono text-accent-teal">.cfm</code> templates and the modern
          <code className="font-mono text-accent-teal"> api/*.cfc</code> endpoints. That means the legacy screens keep
          working unmodified while the React app is built incrementally against the same source of truth - the
          textbook "strangler fig" approach to legacy modernization.
        </p>
      </Card>

      <div className="grid grid-cols-1 gap-6 lg:grid-cols-2">
        <Card title="ColdFusion Backend Overview">
          <p className="text-sm text-slate-400">
            <code className="font-mono text-accent-teal">Application.cfc</code> wires up services at application start
            and routes any <code className="font-mono text-accent-teal">/api/*</code> request through a lightweight
            hand-rolled dispatcher (<code className="font-mono text-accent-teal">api/router.cfm</code>), so the "how do
            you extract an API from legacy CFML" story stays visible without a heavyweight framework in the way.
          </p>
        </Card>
        <Card title="React Frontend Overview">
          <p className="text-sm text-slate-400">
            Vite + React Router + Tailwind, with a small service layer (<code className="font-mono text-accent-teal">lib/api.ts</code>)
            that talks to the CFML API and transparently falls back to bundled mock data - clearly labeled - if the
            local backend isn't running yet.
          </p>
        </Card>
      </div>

      <Card title="Docker Deployment Story">
        <p className="text-sm text-slate-400">
          <code className="font-mono text-accent-teal">docker-compose.yml</code> runs Postgres and the CFML API
          together locally. In production, the React app deploys to Vercel, the CFML API runs as a container on any
          container-capable host (Render, Railway, Fly.io, AWS, Azure, or a VPS), and Postgres moves to a hosted
          provider. See the root README for full setup instructions.
        </p>
      </Card>

      <Card title="Resume Bullet">
        <p className="rounded-lg border border-accent-blue/30 bg-accent-blue/5 p-4 text-sm text-slate-200">
          Built a ColdFusion-to-React modernization dashboard using a Dockerized CFML backend, React, TypeScript,
          PostgreSQL, REST-style APIs, migration tracking, role-based access, audit logging, and side-by-side legacy
          vs modern workflow comparison.
        </p>
      </Card>

      <ModernizationRoadmap />
    </AppShell>
  );
}
