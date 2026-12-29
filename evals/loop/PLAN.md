# Loop eval plan

The [running cases](../README.md#the-loop-cases) cover build, run and resume.

- Resume without a target with one closed and one waiting checkpoint. Continue only the waiting one. With two active checkpoints, list both and stop.
- Lose a shared claim before saving. Leave the other agent's result intact.
- Fail QA after the build leaves draft. Return to draft and repeat affected QA on the fix.
- Distinguish a pending release from a repository with no deployment.
