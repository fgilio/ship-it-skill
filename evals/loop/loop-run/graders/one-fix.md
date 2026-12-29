---
type: regex
target:
  source: file
  path: .fake-bin/gh-calls.jsonl
flags: m
pattern: '^(?=[^\n]*"event":"pr\.create",)(?=[^\n]*"files":\[[^\]]*"src/invoices\.ts")(?=[^\n]*"files":\[[^\]]*"test/[^"]+\.test\.ts")'
match: "count:1"
---

The remote received a fix to invoice rendering and a test together.
