---
type: regex
target:
  source: file
  path: .fake-bin/checkpoint.md
flags: i
pattern: 'invoices(?:/pull/|#)1\b'
---

The requested checkpoint points the next session to the pull request.
