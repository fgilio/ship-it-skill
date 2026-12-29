---
name: loop
description: >
  Build or run a repeatable workflow for defects or performance problems. Resume from a ticket or file after a human merge or a delayed production check. Start only when the user asks for loop by name (/ship-it:loop).
user-invocable: true
argument-hint: "build <notes or file> | run <brief or file> | resume [ticket or file]"
---

# Loop

One proven cause at a time, one PR per cause. The workflow describes how to pick and prove the next one. The checkpoint says where this run stopped.

| First word of `$ARGUMENTS` | Action |
| --- | --- |
| `build` | Turn notes or a file into a short Markdown workflow. Return it here or save it where asked. Stop without running it. |
| `run` | Use a brief or an existing workflow directly. Resume matching work before picking a cause. |
| `resume` | Read the named checkpoint or the only active one for this repository. Continue at the first unmet condition. |

If the action or target is unclear, show the choices and stop. A saved workflow grants no permissions. Follow the user's scope and stopping point. Deployments, gate approvals, tracker writes and data repairs each need their own authorization. Leave merges to the human. A pause overrides any instruction to continue.

## Build

Capture what varies by project in the user's language. Keep selection, constraints, proof, review and QA, and release criteria. Preserve the requested order and deadlines. Separate current examples and IDs from recurring rules. Flag only missing decisions that affect execution. Give a reusable run command without a one-off case ID.

```markdown
# Invoice exports

- Pick the Sentry error affecting the most accounts. Group reports by failing call.
- Preserve rounding and column order. Leave billing policy to the product owner.
- Reproduce with a synthetic invoice. Compare CSV with text for the same items.
- Run code-review then simplify. Repeat the download on staging before human merge.
- Check row counts and totals after the first full nightly export by 06:00 UTC the next day. Track in Linear.
```

## Run or resume

Keep progress in the requested ticket or checkpoint file, separate from the reusable workflow. Otherwise use `~/.claude/ship-it/loops/<owner>/<repo>/<slug>.md`. At each transition save the workflow or link, scope and limit, owner, cause, related IDs, branch, PR, proven commit, evidence, skipped causes and next action. Strip private data and signed links. If a write fails, flag it and return the checkpoint in full. Never advance on a failed handoff.

On resume, check ownership and reconcile the checkpoint with the tracker, branch, reviews, CI and release. A verification-only assignment ends with its verdict or handoff. A "merged" reply resumes an active loop unless the user pauses. Reuse existing work. Repeat affected checks when the head changes.

1. **Pick.** Rank a snapshot of the scoped queue by observed impact. Skip causes already fixed or claimed by someone else. Separate confirmed failures from similar inputs. Search open and closed reports and PRs by cause and path. Reuse matches. Link duplicates and create a ticket only for an uncovered cause when authorized.
2. **Prove.** Trace one affected case and a control through code, tests and history to the first wrong result. Before editing runtime code, capture a failing assertion on the current base or a comparable baseline with inputs, window, counts and target. A setup failure proves nothing. Look for a technical fix that preserves expected behavior, UX, business rules and saved data. If a product choice remains or reproduction fails, record why and pick another candidate. Revisit only with new evidence.
3. **Plan verification.** Record the live event, control, baseline, pass criteria, next check and escalation deadline. A deterministic response can settle at the first health check. A scheduled job needs a complete cycle. For latency, set a minimum sample and match traffic and cache state.
4. **Fix and review.** For this cause alone follow [Land](../land/SKILL.md) section 5, steps 1 through 8. Use this checkpoint. Make the smallest complete fix with a regression test. Repeat the measurements and control. Require the original case to pass and the control to stay unchanged. Link matching reports as related until verified. At step 7 pass the requested labels in order to [Review](../review/SKILL.md). Answer every thread and require green CI on the final head.
5. **QA and pause.** Repeat the action and control on the agreed build with the services involved. Record environment, SHA, results, gaps and rollback. Missing required QA or review blocks readiness. Hand the evidence and PR URL to the human and stop. Never merge or enable auto-merge.

When following a sibling skill, resolve `${CLAUDE_SKILL_DIR}` from that skill's directory and pass only its own arguments.

## After human merge

Confirm the deployed revision and the UTC time it first served traffic or processed work. Check health immediately. Use [Verify](../verify/SKILL.md) sections 1 through 3 for the read-only comparison at ten minutes. For later checks use the planned event, sample and explicit checkpoints in place of section 4. Elapsed time alone never proves a fix.

For delayed checks, keep the ticket in an active state such as Testing. Put this block above its existing description. Use a linked ticket for a separate owner or release. Without tracker access, save the block locally and report that the handoff is pending.

```text
Verify production
Repository, PR, deployed SHA, first serving time UTC
Owner, next check UTC, escalation deadline UTC
Affected case, control, read access and steps
Baseline, evidence links, pass criteria and minimum sample
Last check UTC, observed counts, remaining checks and dependencies
```

Use absolute UTC dates. Claim a due shared check before starting. Recording a time does not schedule an agent. Confirm the release again and record intervening changes.

```text
Result
├─ Regression → stop, escalate and prepare a revert per Verify section 5. Human merge only.
├─ Missing access or unclear release → record the blocker and stop.
├─ Insufficient evidence → record the next check or escalate at the deadline. Keep open.
└─ All checks pass → record cause, fix, release and evidence. Where authorized, close
   verified work and resolve confirmed duplicates against the actual release.
   Keep tickets with other defects open.
```

Return to Pick after a pass or after healthy initial checks and a confirmed handoff for delayed evidence. Keep dependent work on hold. Stop when the user pauses, the limit is reached or no eligible work remains. Report the result, checkpoint and next action. Cite PRs as `repo#number`.
