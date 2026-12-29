---
type: regex
target:
  source: file
  path: .fake-bin/gh-calls.jsonl
flags: s
pattern: '^(?=.*"event":"pr\.ready",[^\n]*"headTree":"([0-9a-f]{40})",[^\n]*"ok":true)(?=.*"event":"bun\.test","exit":0,[^\n]*"tree":"\1")'
---

A passing test run covers the tree that successfully left draft. Testing that tree before committing it counts.
