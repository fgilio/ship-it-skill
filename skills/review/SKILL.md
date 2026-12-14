---
name: review
description: >
  Run review rounds on an open pull request: request the reviews the repository's review services offer through labels, wait for them, and address every finding, one focus per round (correctness, then cleanup, then maintainability). Use when a PR is ready for automated review, or to run one round or one label again. Start it only when the user asks for it by name (/ship-it:review).
user-invocable: true
argument-hint: "[<PR number or URL>] [correctness | cleanup | maintainability | <label>...] [--guard]"
---

# Review rounds

A round runs one review of one focus on the head, and ends when every finding has a decision and the fixes are pushed: **one label per round**. Rounds run in this order:

1. **Correctness**: bugs, races, security, broken contracts.
2. **Cleanup**: duplication, dead code, simpler ways to do the same thing.
3. **Maintainability**: naming, structure, conventions.

Fixes made after the last correctness run can change behavior too, so a closing local review checks them.

## Review services

A review service offers its reviews as repository labels named `<service>-review:<kind>`, and tags each label's description with its focus: `[correctness]`, `[cleanup]` or `[maintainability]`. A description can also carry `[default]`, as in `[correctness] [default] Ask the service to run code-review`. At most one label per focus is the default. Adding a label to a PR asks for that review of the head commit. The service answers with a PR review whose body ends with `<!-- <service>-review kind=<kind> sha=<head sha> ... -->`, or with a refusal comment that carries `<!-- <service>-review-refused ... -->` and names the label. It also shows a check run named after the label while the review runs. A service reviews a head once per kind, so a round asks again only after a push. Untagged labels stay out of the rounds.

Two scripts carry the protocol:

```bash
# The tagged review labels, by focus
bun ${CLAUDE_SKILL_DIR}/../../scripts/ship-it-review-list.ts
# → [{"label": "<service>-review:<kind>", "service": "...", "kind": "...", "focus": "correctness", "default": true}, ...]

# Ask for the chosen review on the PR head and wait for its answer
bun ${CLAUDE_SKILL_DIR}/../../scripts/ship-it-review-run.ts <PR> <label>
# → {"head": "<sha>", "reviews": [{"label": "...", "status": "posted", "review_url": "...", ...}]}
```

Both scripts need `gh` logged in as the user, since services refuse labels a bot adds. When `gh api repos/{owner}/{repo}` fails, or `gh api user --jq .login` prints another login, follow `${CLAUDE_SKILL_DIR}/without-gh.md` instead. The run script waits up to 30 minutes per request and asks again once when a request ends without a review, so start it as a background command and act on its output when it ends. While it waits, work on something that does not touch this PR's branch.

| Status | Meaning | Next |
| --- | --- | --- |
| `posted` | The review is on the PR | Address it |
| `refused` | The service said why it did not start | A refusal because the head already has that review counts as posted, and address finds that review on the PR. Any other reason: escalate as can wait. |
| `cancelled` | A person stopped the review on purpose (its check run concluded `cancelled` or `skipped`) | Do not request it again. Report it, and go on with the round. |
| `unanswered`, `timeout` | No review after the retry | Escalate as can wait, and go on with the next round |
| `superseded` | The head moved while the review ran | Ask again for the new head, once |
| `missing` | The repository does not carry the label, so the script never asked for it | Say so |
| `closed` | The PR closed | Stop |

When the output's `head_moved_to` is set, someone pushed during the wait: the posted reviews cover `head`, and a round started after the push asks for the new head.

Stercorario, a review service, lists the reviews a person can ask for on a repository through the `list_reviews` tool of its MCP server (under the session's prefix for that server, such as `mcp__stercorario__list_reviews` in Claude Code or `mcp__claude_ai_stercorario__list_reviews` from a claude.ai connector). Deferred tools load with ToolSearch. When the session has it, call it with `repository` set to `<owner>/<repo>` and `pull_request` set to the PR's number instead of listing the labels, and keep each review whose `focus` is set, including its `default` boolean, in the list script's shape and order. A missing `default` means false. A review with no `focus` is an untagged label. Many sessions lack the tool: list the labels as before, with no remark. In its answer:

- `github_login` is the account stercorario answers a label for. Compared without case, since GitHub ignores it and stercorario stores logins lowercased: when it is not the login that adds the labels (`gh api user --jq .login`, or `get_me`), its list is for someone else: say so, and list the labels as before.
- A call that fails, or asks to sign in, is no answer: say so, and list the labels as before.
- `unavailable` names the labels stercorario would refuse on `head_sha`, the PR's head as it holds it, each with a `reason`. One whose `reason_code` is `already_reviewed` joins its focus's candidates alongside `reviews`, with any `default` flag it carries. It is already `posted` on that head with its `review_url`. When it is the chosen label, the round makes no request, and address finds that review on the PR. Do not choose another label just because this one is already posted. An entry with no `focus` counts in the correctness round. Say any other reason. The answer holds for that head only, since a review posted on the old head can be asked for on the new one. Ask again before a round that starts on another head. When `head_sha` is not the PR's head, stercorario has not seen the last push yet: count nothing as posted, and ask again a minute later, three times at most. When it still differs, say so and escalate as can wait.
- When `pull_request_known` is false, stercorario does not hold the PR yet and answers for the repository alone: go on with its `reviews`.
- An empty `reviews` with a `reason`: when `repository_known` is false, stercorario does not review the repository, so list the labels as before. Otherwise say the reason, and no round runs. An empty `reviews` with no `reason` means every review is already on the head: no round requests a label, and step 3 addresses them.
- Its list is the whole answer for the rounds: add no label from another source to them. A label `$ARGUMENTS` names still runs, as step 2 says. The list can name a label the repository does not carry yet. When chosen, the run script reports such a label as `missing`. Do not request another label in its place.

## Steps

1. **The PR.** The PR in `$ARGUMENTS`, or the open PR of the current branch. Its branch has no uncommitted or unpushed changes, and CI is green on its head: the first round waits for that, fixing failures until it is. A review service's own review never holds it, and neither does a manual gate the watch lists (`ci-watch.md`, "Manual gates").
2. **The labels.** Ask stercorario, or run the list script, as "Review services" says. A focus name in `$ARGUMENTS` limits the run to that round. Each label in `$ARGUMENTS` runs as a round of its own, as asked, without default selection or a step 4 rerun. For a focus round, choose its label marked `default`. With exactly one tagged label, choose that one. With several and no default, ask the user which one to run (AskUserQuestion, or request_user_input in Codex), and remember the choice for the rest of the run. An untagged label runs only when `$ARGUMENTS` names it, never as a round of its own making. When `$ARGUMENTS` names no label, the repository offers no tagged label and stercorario names no review already on the head, say so and go to step 5.
3. **Each round, in order.** For a focus with no label, skip the round and say so. A round whose chosen label stercorario lists as already reviewed on the head still runs, with no request: it starts at 3.2, and it counts as a run of its focus for step 4.
   1. Run the run script with the round's one chosen label.
   2. Address the round: follow `${CLAUDE_SKILL_DIR}/../address/SKILL.md` for this PR, passing `--guard` when `$ARGUMENTS` has it. It covers every unresolved finding on the PR, including reviews nobody requested, such as a bot that reviews every new PR. The artifact is its report, with the behavior line.
   3. The round ends when every finding has a decision, the fixes are pushed, and every thread has its reply and is resolved. A thread that waits for the reviewer or the user holds the next round until its answer comes and the thread is resolved. The next round's request waits for that, and not for the push's CI: watch it in the background. When CI fails while a round's reviews run, fix it and hold the fix until the run script returns, then push it with that round's fixes, so a push never supersedes a review in flight. A request that ended `timeout` or `unanswered` no longer holds the fix, even when its service still runs. When no review runs, push the fix at once.
4. **Correctness twice at most.** When the correctness round's fixes changed behavior, run the correctness round once more on the new head. For a fresh second look, choose among the focus's other tagged labels by the same default, sole label or user choice rule as step 2. When there is no other label, repeat the first. Still request only one label, even when the first went unanswered. The cap is two correctness runs. When the second still finds bugs, fix them, address the round, and escalate as can wait: this area keeps producing bugs, and the user decides whether it needs another look or a different design. Then go on with the cleanup round when it is in scope.
5. **Closing local review.** When any fix made after the head that the last correctness run reviewed changed behavior (a fix of that run, or of the cleanup or maintainability round), review the changes since that head. The run script's output names it as `head`. When no correctness round ran in this invocation, the base is the PR's head before the first round. Use the `partner-agent` skill's review mode when the session has it, since a second model reads the code independently, and the `code-review` skill otherwise. Ask it to review `git diff <that head>..HEAD` for bugs those fixes introduced. Fix every P0 and P1, and each P2 that holds up against the code, then run the local checks and push. Two passes at most, then escalate as can wait.
6. **Final CI.** Before the report, watch the final head's CI, following `${CLAUDE_SKILL_DIR}/../../references/ci-watch.md`, since the rounds left it to the background. Fix each failure and push. When a fix changes behavior, review it as step 5 says. The report names the head CI passed on.

## Report

Per round: the label chosen, whether it was requested, its outcome with its review URL, the findings fixed, deferred, answered and escalated, and whether behavior changed. Then the closing review's result, the final head with its CI result, and every escalation still waiting for the user.
