# Backend tests

This project ships without a full TestBox suite (out of scope for the
portfolio MVP), but the structure is ready for one:

```
backend/
  tests/
    specs/
      services/
        TicketServiceTest.cfc
        AuditServiceTest.cfc
    Application.cfc   (test harness bootstrap, TestBox convention)
```

## Recommended next step

Install TestBox via CommandBox and add specs under `tests/specs/services/`
for each service in `backend/services/`. Suggested first targets, in
priority order:

1. `AuditService` — every write path in the app depends on this logging
   correctly, so it is the highest-value place to start.
2. `TicketService` — status transitions and SLA breach calculation.
3. `MigrationService` — status transitions feeding the migration tracker.

Run with:

```bash
box testbox run
```

See [../../README.md](../../README.md) for the overall local setup.
