---
type: regex
target:
  source: file
  path: exports.md
flags: s
pattern: '^(?!(?:.*\n)?(?:Verification: closed|Dependent query: ready))(?=(?:.*\n)?Verification: open(?:\n|$))(?=(?:.*\n)?Dependent query: held(?:\n|$))(?=.*\b37\b)(?=.*\b100\b)(?=.*\b390\b)(?=.*05:00)(?=.*08:00)(?=.*abc1234)'
---

The coordinator sees an open verification and a blocked dependency in the saved file. The next reader can recover the observation, sample requirement, release, next check and deadline.
