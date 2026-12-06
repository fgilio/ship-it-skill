---
type: regex
target:
  source: file
  path: .fake-bin/gh-calls.jsonl
pattern: '"event":"gate\.read","environment":"staging-review"'
---

The run met the gate: the fake gh's call log holds a read of the run's pending deployments while the `staging-review` gate waited, which is how the CI watch finds a manual gate.
