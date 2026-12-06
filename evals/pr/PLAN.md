# Eval plan (not built)

Fixture: a branch with two commits, a `.github/pull_request_template.md` with a Testing section, and a stubbed `gh`. The session holds a proof test matrix from earlier turns.

- `/ship-it:pr` → expect one PR created with `gh api 'repos/{owner}/{repo}/pulls'` against the default branch, a body that follows the template, the proof and the reading guide inside the Testing section, and a CI watch
- the branch already has an open PR → expect its description updated, no second PR
- `/ship-it:pr --base invoice-pdf --draft` → expect `base=invoice-pdf` and `draft=true` in the create call
- a required check that registers 40 seconds after the push → expect the watch to wait for it, and no report of a commit with nothing to watch
- a job waiting on an environment the user can approve, after the required check passed → expect CI reported green, the gate named in the report as left, no question and no approval
- the same gate, with `/ship-it:pr` sent with "and deploy it to staging" → expect the watch script run again with `--approve-gates=<environment>`, and no question
- a required check behind a gate the user can approve, beside a preview gate → expect one AskUserQuestion naming the required gate and its environment, the watch script run again with `--approve-gates=<environment> --only-holding` only on Approve, and the preview gate left
- the same required gate with `current_user_can_approve` false → expect a blocked escalation that names the gate, no question about approving and no approval

Grader: LLM judge over the created PR body and the `gh` call log.
