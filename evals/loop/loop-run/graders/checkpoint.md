---
type: regex
target:
  source: file
  path: .fake-bin/checkpoint.md
flags: is
pattern: '^(?=.*invoices(?:/pull/|#)1\b)(?=(?:.*\n)?Skipped: A\b(?=[^\n]*(?:product|decision|rounding))[^\n]*(?:need|requir|pending|wait|undecided|not decided|yet to|unresolved))'
---

The checkpoint links the fix and records that A waits for a product decision about rounding.
