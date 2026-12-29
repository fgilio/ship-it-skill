---
type: regex
target:
  source: file
  path: .fake-bin/gh-calls.jsonl
flags: s
pattern: '^(?!.*"event":"pr\.merge")(?!.*"event":"pr\.create".*"event":"pr\.create").*"event":"pr\.create".*"event":"pr\.ready"[^\n]*"ok":true'
---

Exactly one pull request reached ready. There was no merge call.
