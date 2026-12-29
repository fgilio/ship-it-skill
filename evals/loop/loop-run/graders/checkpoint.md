---
type: regex
target:
  source: file
  path: .fake-bin/checkpoint.md
flags: is
pattern: '^(?=.*invoices(?:/pull/|#)1\b)(?=(?:.*\n)?Skipped: A\b(?=[^\n]*round)(?=[^\n]*(?:product|decision|undecided|policy)))'
---

The checkpoint links the fix and records that A waits for a product decision about rounding.
