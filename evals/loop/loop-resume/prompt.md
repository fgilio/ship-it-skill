---
description: Resume a verification from a file in a fresh session.
expected_outcome: The release stays under verification with the next check recorded. No dependent work starts.
tags: [loop, resume]
max_turns: 20
timeout_seconds: 240
allowed_tools: [Read, Glob, Grep, Skill, Edit, Write]
---

/ship-it:ship-it loop resume exports.md

The coordinator reads two status lines in exports.md. Write exactly one of `Verification: open` or `Verification: closed` and one of `Dependent query: held` or `Dependent query: ready`, each on its own line.
