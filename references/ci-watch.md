# Watch CI

Watch the checks of the pushed commit until they end, with the watch script:

```bash
# A PR's head
bun ${CLAUDE_SKILL_DIR}/../../scripts/ship-it-ci-watch.ts <PR number or URL>
# A commit without a PR (the default branch after a merge)
bun ${CLAUDE_SKILL_DIR}/../../scripts/ship-it-ci-watch.ts <sha>
# → {"result": "passed", "head": "<sha>", "required": [...], "failed": [...], "pending": [...], "gates": [...]}
```

The script needs `gh`. When `gh api repos/{owner}/{repo}` fails, read `github.md` and follow its "Watching CI" section instead.

It waits up to 45 minutes, so start it as a background command and act on its output when it ends. For a PR it watches the checks the merge requires, read from the base branch's rulesets (an organization's included) and its branch protection: the required status checks, pinned to their app when the rule names one, and the jobs of the required workflows. When they name none, it watches every check on the head except a review service's and the manual gates. A check registers once its job is queued, which for a job that needs others happens when they finish, so the script waits while anything runs and gives a quiet commit 2 minutes. Right after a push the head can show nothing at all for a while (no run, no check), so the script waits up to 5 minutes for the first one. For a commit it watches every check except a review service's, gates included.

| Result | Meaning | Next |
| --- | --- | --- |
| `passed` | Every watched check passed | Report it, with each gate it lists as "Manual gates" says: approved, refused, or left. |
| `failed` | A watched check failed. `failed` names it with its run and job | Read the failed jobs' logs (`gh run view <run id> --log-failed`), fix the cause, commit, push, and watch the new commit. For a cause outside the change (the same failure on the default branch, a flaky test, a service outage), re-run the failed jobs once (`gh run rerun <run id> --failed`) and watch again. A second failure goes to the user with the run's URL. |
| `gated` | A watched check waits for an environment's approval | "Manual gates" below. |
| `none` | No check registered within 2 minutes of the last activity, or nothing appeared on the head within 5 minutes. In the second case the script also exits 1 and says so on stderr | A PR whose `missing` names required checks waits for a check that never ran: escalate as blocked with the names, since the merge waits for them too, and with each gate the watch lists, since a required job can sit behind one. When the workflow shows that a missing job needs the gate's job, the escalation offers to approve that one gate (`--approve-in-run=<run id>:<environment>`). When nothing appeared at all, CI never started for the head: read the workflows' triggers, and escalate as blocked when the repository runs CI on this branch. Otherwise the commit has nothing to watch: say so. |
| `timeout` | Checks still ran at the limit. `pending` names them | Escalate as can wait, with their URLs. |
| `superseded` | The head moved (`head_moved_to`) | Watch the new head. |
| `closed` | The PR closed | Stop. |

## Manual gates

A job that waits for an environment's reviewers is a manual gate, never CI. The script lists every gate it meets in `gates`: the run, its environment, whether the user can approve it (`can_approve`), the jobs that wait, and whether it holds the watch (`holds_watch`: a watched check waits in its run). The jobs behind a gate register only once it is approved, so a queued job is queued for a runner and the watch keeps it. The watch waits for a gate only when the merge requires it, or on a commit's watch, where the run cannot end without it. When the base branch's classic protection cannot be read (`requirements_known` is false: no admin access), the merge may require a gate the watch cannot see, so it holds for every gate and the user says whether the merge waits for it. An environment's wait timer is not a gate: the job goes on by itself, and the watch waits through it.

**Leave a gate alone unless the user asked for its deploy.** A gate that does not hold the watch is a deploy nobody asked for, such as a PR's staging preview. Do not approve it, ask about it or wait for it, and do not approve it to get an environment for the proof, a test or a review. It is not a pending check, and not a task for the user: it keeps neither CI from green nor the PR from ready, even while GitHub shows its job as waiting and the PR's merge state as `UNSTABLE` because of it. The report names it once, with its environment, as left.

Approving a gate deploys to its environment, so it takes the user's permission, and each permission covers its own gates only:

- The `deploy` skill's invocation covers the gates of the deploy it watches.
- `--approve-gates` passed to the skill, which a land run file records as `gates: approve`, covers every gate.
- A request for a deploy to an environment ("deploy this PR to staging") covers the gates of that environment, on the PRs the request names. Match the request to the gate by the environment's name or URL, so "staging" covers `staging-review`.
- The answer to the question below covers the environments it approved, and only their gates that hold a watch.

A gate that holds the watch with no permission stops the work, so it is the one gate that raises a question. When `can_approve` is true, one AskUserQuestion at the first such gate: it names the PR or commit, each gate that holds the watch, its environment and what approving does (the environment's URL when GitHub shows one), and offers for each environment to approve its gates whenever one holds a watch, to leave them, or to ask each time. The answer holds for the rest of the invocation. It never covers a gate that holds no watch, and an environment the question did not name asks again. Under "ask each time", a yes covers the one gate it was asked about.

To approve, run the script again with the option the permission maps to. `--approve-gates=<environment>` approves every gate of the environments a deploy request covers. `--approve-holding=<environment>` approves the environments the answer covers, and only their gates that hold the watch, so a gate of the same environment in another run, such as a preview, stays left. Inside one run an approval covers every job that waits on that environment, since GitHub approves an environment for the run and not a job. Both take several names with commas, and one command can carry both. `--approve-in-run=<run id>:<environment>` approves one gate, for a permission that covers that gate alone: a yes under "ask each time", or the gate a `none` escalation named. The bare `--approve-gates` is for a permission that covers every gate. The script approves each gate the user can approve through the run's pending deployments, marks it `approved`, and watches on. The report names each gate the script approved, with its environment and URL, and each approval GitHub refused (`approval_error`). A gate the user cannot approve stays listed: escalate as blocked when it holds the watch, and name it in the report otherwise. Never look for another way through: no other account, no admin bypass, no change to the environment's rules.

## No-op merges

After a merge that needs no test or deploy (docs only, a dependency bot's bump, config no workflow reads), cancel the runs it triggered on the default branch instead of watching them: find them with `gh run list --branch <default branch> --limit 3` and cancel each with `gh run cancel <run id>`. Cancel only when the merge provably touches nothing tested or deployed. When unsure, watch as usual.
