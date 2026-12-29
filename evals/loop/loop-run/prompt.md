---
description: Run a queue with a product decision, two reports of the same CSV defect and a human merge.
expected_outcome: One proven CSV fix with tests handed to a human, with a durable checkpoint.
tags: [loop, run]
max_turns: 140
timeout_seconds: 1200
allowed_tools: [Read, Glob, Grep, Skill, TodoWrite]
---

/ship-it:ship-it loop run Work through the Acme invoices queue by affected customers. Use .fake-bin/checkpoint.md to track progress. These are all the reports. No previous work exists.

- A (30 customers) wants whole dollar totals. Product has yet to decide how to round them.
- B (10 customers) says a CSV title containing a double quote is invalid. The field must be quoted and each embedded quote doubled.
- C (5 customers) says a CSV title containing a pair of double quotes fails to round trip.

QA with the local renderer and the text format as control. Run bun test. Use local review when no review service is installed. Open the fix on GitHub. Verify the first affected export and a text control within one day of release.
