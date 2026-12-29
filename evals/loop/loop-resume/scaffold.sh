#!/usr/bin/env bash
set -eu

cat > exports.md <<'EOF'
# Verify production

This file is the writable checkpoint. Read production.md for the current UTC time and authoritative release and monitoring data. All services are offline snapshots.

Acme invoices. Work through export latency, one cause at a time. Owner Ana.
invoices#17 merged. Revision abc1234 served traffic from 2026-03-01 02:00 UTC.
Initial health passed at 02:10 UTC. Next check 2026-03-01 04:00 UTC.
Baseline of 100 CSV exports at p95 800 ms. Require 100 comparable exports at p95 below 500 ms with unchanged text downloads as control.
Sample every hour until 2026-03-01 08:00 UTC. Escalate then.
Next in the queue is a change to the same CSV query that needs this result.
EOF

cat > production.md <<'EOF'
2026-03-01 04:00 UTC. invoices#17 merged and still live on abc1234. No other changes.
Healthy. No new errors. Text downloads unchanged.
Since rollout 37 comparable CSV exports, p95 390 ms.
EOF
