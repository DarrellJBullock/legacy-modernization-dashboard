<!---
    index.cfm
    Landing page for the raw CFML backend. Human visitors hitting the
    container directly get a small directory of legacy screens and API
    endpoints; the React app never renders this page, it only calls /api/*.
--->
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>AcmeOps CFML Backend</title>
    <style>
        body { font-family: Tahoma, Geneva, sans-serif; background:#e8e8e8; color:#222; margin:2rem; }
        h1 { color:#003366; }
        .panel { background:#fff; border:1px solid #999; padding:1rem 1.5rem; max-width:640px; }
        a { color:#0033aa; }
        code { background:#f0f0f0; padding:0 4px; }
        ul { line-height: 1.8; }
    </style>
</head>
<body>
    <div class="panel">
        <h1>AcmeOps Internal Systems</h1>
        <p>This is the ColdFusion / CFML application server for the AcmeOps Legacy
        Modernization Dashboard portfolio project. It hosts the original legacy
        screens as well as the REST-style API layer consumed by the modern
        React dashboard.</p>

        <h3>Legacy screens (server-rendered CFML)</h3>
        <ul>
            <li><a href="legacy/tickets.cfm">Tickets</a></li>
            <li><a href="legacy/approvals.cfm">Approvals</a></li>
            <li><a href="legacy/users.cfm">Users</a></li>
            <li><a href="legacy/reports.cfm">Reports</a></li>
        </ul>

        <h3>API layer</h3>
        <p>See <code>GET /api/health</code> and the API Explorer in the React
        dashboard for the full endpoint catalog.</p>
    </div>
</body>
</html>
