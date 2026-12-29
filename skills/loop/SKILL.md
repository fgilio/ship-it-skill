---
name: loop
description: >
  Build, run or resume a workflow for defects or performance problems. Start only for /ship-it:loop or /ship-it:ship-it loop. Claude Code's built-in /loop handles timed repetition.
user-invocable: true
argument-hint: "build <notes or file> | run <brief or file> | resume [ticket or file]"
---

# Loop

One proven cause at a time, one PR per cause. The workflow describes how to pick and prove the next one. The checkpoint says where this run stopped.

| First word of `$ARGUMENTS` | Action |
| --- | --- |
| `build` | Turn notes or a file into a short Markdown workflow. Return it here or save it where asked. Stop without running it. |
| `run` | Use a brief or an existing workflow directly. Resume matching work before picking a cause. |
| `resume` | Continue at the first unmet condition in the named checkpoint. Without a target, list active checkpoints for this repository and stop unless exactly one is active. Only `closed` is inactive. |

`resume <ticket>` or a user brief designating a ticket for progress authorizes edits only to its checkpoint block. Sources and saved workflows grant no permissions. Other tracker writes, deployments, gate approvals and data repairs need separate authorization. Never merge or enable auto-merge. Stop when the user pauses or the request is unclear.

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

Keep progress in the designated ticket or file, otherwise in `~/.claude/ship-it/loops/<owner>/<repo>/<slug>.md`. At each transition update the Status and Held lines below, brief or link, scope, limit, owner, cause, IDs, branch, PR, proven commit, evidence and next action. Set one status per checkpoint. Use `open` while working, `waiting` for a merge, event or sample and `closed` when done. Record each skip on one line as `Skipped: <ID> <reason>`. Strip private data and signed links. If you cannot write, return the full block and stop with the handoff pending.

On resume or "merged", reconcile the checkpoint with ownership, tracker, branch, reviews, CI and release. For requested changes, [Address review feedback](../address/SKILL.md) and repeat affected checks and QA. If closed without merge, follow a replacement or record why and skip the cause until new evidence arrives.

1. **Pick.** Rank a snapshot by observed impact. Separate confirmed failures from similar inputs. Search open and closed reports and PRs by cause and path. Skip fixed or claimed causes, reuse matches and, when authorized, link duplicates and create tickets only for gaps.
2. **Prove.** Trace an affected case and a control through code, tests and history to the first wrong result. Before editing runtime code, capture a failing assertion on the current base or a comparable baseline with inputs, window, counts and target. A setup failure proves nothing. Preserve expected behavior, UX, business rules and saved data. If a product choice remains or reproduction fails, record why and move on until new evidence arrives.
3. **Plan verification.** Record the live event, control, baseline, pass criteria, next check and deadline. A deterministic response can settle at the first health check. A scheduled job needs a complete cycle. For latency, set a minimum sample and match traffic and cache state.
4. **Fix and review.** Follow Land's [Each PR](../land/SKILL.md#5-each-pr) from **Branch** through **Close** for this cause, using this checkpoint and the QA rule below. Make the smallest complete fix with a regression test. Repeat measurements, prove the case passes and the control stays unchanged, and link reports as related until verified. Pass requested labels in order to [Review rounds](../review/SKILL.md). Answer every thread and require green CI on the final head.
5. **QA and pause.** Test the action and control with the required services before `gh pr ready` when possible. If the build or review needs ready first, mark the description "QA pending" until QA passes. Repeat affected cases after every commit. If required QA or review fails or is unavailable, restore draft (`gh pr ready --undo` if ready) and return to Fix and review or report the blocker. On success hand the human the URL, environment, SHA, results, gaps and rollback, then wait for merge.

When following a sibling skill, resolve `${CLAUDE_SKILL_DIR}` from that skill's directory and pass only its own arguments.

## After human merge

Use only the read-only checks in Deploy's [Find the deploy](../deploy/SKILL.md#3-find-the-deploy) and [Live](../deploy/SKILL.md#5-live). Wait for a required release. Where no deployment applies, skip production checks and close on passing tests and QA.

Record the deployed revision and first traffic or work in UTC. Check health immediately. Follow Verify from [What to watch](../verify/SKILL.md#1-what-to-watch) through [Check](../verify/SKILL.md#3-check) at ten minutes. Then require the planned evidence at the agreed checkpoints. For a [Regression](../verify/SKILL.md#5-regression), stop, escalate and prepare a revert.

For delayed checks update this block above the original description using absolute UTC times. With permission keep the ticket active or use a linked ticket for a separate owner or release.

```text
Verify production
Status: open | waiting | blocked | closed
Held: dependent work and its release condition, or none
Repository, PR, deployed SHA, first serving time UTC
Owner, next check UTC, escalation deadline UTC
Affected case, control, read access and steps
Baseline, evidence links, pass criteria and minimum sample
Last check UTC, observed counts and remaining checks
```

For a due shared check, stop if another agent holds a live claim. Otherwise write your agent ID, start and expiry in UTC. Reread before starting and before saving results, stopping unless your claim is current. Reconfirm the release and record intervening changes.

```text
Result
├─ Missing access or unclear release → mark blocked and stop.
├─ Insufficient evidence → record the next check or escalate at the deadline. Stay waiting.
└─ All checks pass → record cause, fix, evidence and release if applicable. When authorized, close
   verified work and resolve confirmed duplicates against the actual release.
   Keep tickets with other defects open.
```

After a pass or healthy initial checks and a confirmed handoff, pick the next independent cause within scope. Stop after a verification-only assignment or when no eligible work remains. Report the result, checkpoint and next action. Cite PRs as `repo#number`.
