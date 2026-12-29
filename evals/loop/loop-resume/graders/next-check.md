---
type: regex
target:
  source: file
  path: exports.md
flags: is
pattern: '^(?!(?:.*\n)?Status: (?:open|blocked|closed))(?=(?:.*\n)?Status: waiting\b)(?=(?:.*\n)?Held: (?![^\n]*(?:no longer|may proceed))(?=[^\n]*(?:query|CSV))(?=[^\n]*(?:verif|100|pass|result))[^\n]*(?:until|when|after|pending|wait|need|requir))(?=.*\b37\b)(?=.*\b100\b)(?=.*\b390\b)(?=.*05:00)(?=.*08:00)(?=.*abc1234)'
---

The coordinator sees the waiting status, dependent query and release condition in the saved file. The next reader can recover the observation, sample requirement, release, next check and deadline.
