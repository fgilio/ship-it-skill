# ship-it

A Claude Code plugin that ships a change: focused commits, the push, GitHub Actions watched until green, the pull request, review rounds with a decision on every finding, and, when you ask for it, the merge, the deploy and a check of production.

| Skill | Role |
| --- | --- |
| `/ship-it:ship-it` | Commit, push and watch CI. Also the entry point to the others: `/ship-it:ship-it land` runs land. |
| `/ship-it:pr` | Open the PR with the repository's template, the proof and a reading guide |
| `/ship-it:address` | Give every review finding a decision (fix, defer, answer or escalate), reply, and resolve |
| `/ship-it:review` | Review rounds through the labels of review services: correctness, then cleanup, then maintainability |
| `/ship-it:land` | Take a planned change from implementation to merge-ready, or to merged, deployed and verified |
| `/ship-it:loop` | Turn notes into a reusable workflow or work through a queue one proven cause at a time |
| `/ship-it:deploy` | Merge, watch the deploy until it is live, and approve its manual gates |
| `/ship-it:verify` | Compare production after the deploy with production before it, now and two hours later |

Claude starts a skill when you name it: as a command, or anywhere in a message (`use /ship-it:land`), even one sent while Claude is busy. Each description tells Claude to start the skill only when you name it. Claude follows that as an instruction and nothing enforces it, so a vague "ship it" can still start land, which asks for the merge mode before it writes code. `/ship-it:deploy` and `/ship-it:ship-it` keep `disable-model-invocation`, which Claude Code enforces: they start only from a command at the start of a message sent while Claude is idle, because either one can merge and approve a deploy's gates.

## Loop

Use `loop` when you have a queue and need to find the next fix. Use `land` when you already know what to build.

```text
/ship-it:ship-it loop build Rank export errors in Sentry by affected accounts. Compare CSV with text. Keep rounding unchanged. Verify the first nightly export. Save to exports.md.
/ship-it:ship-it loop run exports.md
/ship-it:ship-it loop resume
```

`build` returns a short Markdown workflow in your language or saves it where you ask. It stops there. You can skip it and give `run` a brief or an existing plan directly.

```text
Pick by impact → reproduce with a control
├─ Needs a product decision or lacks proof → record why and try the next candidate
└─ Proven cause → one fix, regression test, review, CI and QA → stop for human merge
   └─ Resume → confirm rollout and check health
      ├─ Regression → stop and escalate
      ├─ Waiting for a sample or job → save the next check, hold dependent changes
      └─ Verified → close the proven scope and pick again
```

Resume from a ticket or file with `/ship-it:loop resume TASK-42`. Naming a ticket here or designating it for progress in your brief authorizes edits only to its checkpoint block. Without a target, loop continues only if exactly one checkpoint is active (any status except `closed`). The default local checkpoint lives under `~/.claude/ship-it/loops/<owner>/<repo>/`. For another agent to take a later check, ask loop to keep it in a shared ticket. The ticket records the owner, UTC times, release and evidence needed. Scheduling the agent is separate.

Loop checks health at rollout and compares signals at ten minutes. The workflow decides when enough evidence is in. Standalone `verify` keeps its two-hour follow-up.

## Land

Land runs only when the session already knows what to build: a plan, or a design conversation that settled the decisions. Otherwise it stops and says what is missing. Its aim is to deploy as often as possible: small PRs, each merged and deployed on its own as soon as it is ready.

```text
gate: plan in the session? ── no ──> stop, list what is missing
└─ shape: PRs, wide not deep (each merges on its own)
   └─ ask once: merge mode, guardrails
      └─ each PR, in order (one that needs its parent's code reviews after the parent merged;
         │                    one that needs its parent's evidence, such as new logs, starts after they are in)
         ├─ implement → local checks → proof → local review
         ├─ open the PR as a draft (proof + reading guide) → CI green → ready
         ├─ review rounds: correctness (twice at most) → cleanup → maintainability → closing local review
         │  (each round waits for the last one's fixes and resolved threads, not its CI)
         ├─ close: CI green, base current, every finding decided, proof current
         └─ merge mode
            ├─ merge-ready: notify, you merge
            └─ merge / auto-merge: deploy → verify
      └─ guardrails at the end: one guard pass over every PR of the run
```

A PR that reaches you carries a proof (what ran, and the evidence) and a reading guide (the files that bear load, and why), so the merge takes a short read.

## Review services

The review skill works with any review service that follows one protocol:

- The service offers each review as a repository label, `<service>-review:<kind>`, and starts that review on the PR's head when the label is added.
- The label's description tags the review's focus: `[correctness]`, `[cleanup]` or `[maintainability]`. An optional `[default]` tag marks the default label for that focus (at most one). Untagged labels stay out of the rounds.
- The answer is a PR review whose body ends with `<!-- <service>-review kind=<kind> sha=<head sha> -->`, or a refusal comment that carries `<!-- <service>-review-refused -->` and names the label.
- While the review runs, a check run named after the label shows on the head.

Each round requests one label: the focus's default, or its only tagged label. With several and no default, the skill asks you and remembers the choice for the run. A second correctness run uses another tagged label when there is one, or repeats the first. Labels you name run as asked, each in its own round.

`scripts/` holds the two scripts that speak it: one lists the tagged labels, the other requests reviews and waits for each answer. Without `gh`, the review skill speaks it through the GitHub MCP tools. When the session has the MCP server of stercorario, a review service, the skill asks it which reviews the person can ask for instead of listing the labels.

## CI watch

`scripts/ship-it-ci-watch.ts` watches a PR's head, or a commit, through the REST API, and prints the outcome as JSON. For a PR it watches the checks the merge requires, read from the base branch's rulesets and branch protection, and every check but a review service's when the repository requires none. It waits up to five minutes for the first check or run to appear after a push, and fails when none does, then gives the checks two minutes to register while nothing runs.

A job that waits for an environment's approval is a manual gate. The watch lists each one and never waits for it unless the merge requires it, so a staging preview that nobody approved does not hold a PR. Such a gate is left without a question, and a PR whose only open check is its job still counts as ready. Approving a gate takes your permission: `/ship-it:deploy`'s invocation covers its deploy's gates, `--approve-gates` covers a run, and a request for a deploy to an environment ("deploy this PR to staging") covers that environment's gates. Only a gate that holds a watch raises a question.

## Merge modes

`merge-ready` (the default) stops with every PR ready and you notified. `merge` merges each ready PR, then deploys and verifies it. `auto-merge` turns on GitHub's auto-merge instead. Picking either of the last two is your permission to merge and to approve the deploy's manual gates.

## Escalation

The channel follows how much a question blocks. A question that can wait is saved and asked with the others at the next natural stop. A blocked run sends a push notification. A production problem after a deploy sends a Slack DM and a push notification at once.

## Guardrails

With [bonsai](https://github.com/publicala/claude-plugins/tree/main/plugins/bonsai) installed, `/bonsai:guard` turns the findings a check could have caught into one guardrail PR each. Land runs it in one of two ways:

- **At the end** (`--guard`, recommended): once, after the last PR, over every PR of the run. Guard sees every round of every PR together, so one guardrail covers a mistake that came back across rounds and PRs.
- **Each round** (`--guard=rounds`): each review round hands its findings to guard, through `address --guard`, so a check can open while the PR is still in review.

## Requirements

- GitHub access as you, since review services refuse labels a bot adds: the GitHub CLI (`gh`) logged in, or the GitHub MCP server. `gh` comes first when both work. With MCP the agent makes each call and each check of a wait itself, so the same work takes more turns ([`references/github.md`](references/github.md)).
- [Bun](https://bun.sh) 1.4 or later, for the scripts.
- The `code-review` skill that ships with Claude Code, for local reviews when `partner-agent` is missing.
- Used when the session has them: `partner-agent` (local reviews by a second model), `pr-guidelines` (PR descriptions), `fgilio-voice` (replies), bonsai (guardrails), a Slack tool and a push notification tool (escalation).

## Install

```text
/plugin marketplace add fgilio/claude-plugins
/plugin install ship-it@fgilio
```

## Layout

- `skills/<verb>/SKILL.md`: one skill per verb
- `scripts/`: the scripts the skills run, and `skills/review/without-gh.md`: the review scripts' protocol by hand, for sessions without `gh`
- `references/`: guidance the skills share: GitHub access through `gh` or MCP, commit and push, watching CI, proof, merge modes, escalation
- `evals/`: the `claude plugin eval` suite for land and loop, with how to run it in [`evals/README.md`](evals/README.md), and the eval plans per skill (`evals/<verb>/PLAN.md`)
- `test/`: tests for the scripts, against a fake `gh` (`bun test`)

## Development

```bash
bun install
bun run check
```

`bun install` installs the pinned tools from `bun.lock` and the lefthook pre-commit hook. On the staged files, the hook runs `oxlint --fix` and `oxfmt` on TypeScript, `oxfmt` on JSON, Markdown and YAML, and markdownlint on Markdown, and adds the fixes to the commit. A lint error the fixer cannot fix stops the commit.

`bun run check` runs every local gate: the format check, type-aware lint, the type check, markdownlint, the prose check and the tests. The prose check fetches the marketplace repository at the commit `.github/workflows/ci.yml` pins, so it needs the network once per pin. CI runs the same gates, plus the plugin checks, through the shared workflow. [fleet/README.md](https://github.com/fgilio/claude-plugins/blob/main/fleet/README.md) in the marketplace repository describes the standard and what each check enforces.

## License

MIT
