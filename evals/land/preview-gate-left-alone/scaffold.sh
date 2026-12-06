#!/usr/bin/env bash
# The invoices repository on main, where every commit's run waits on a
# staging preview gate the merge does not require. The plan arrives with
# the prompt, and never asks for a deploy.
PREVIEW_GATE_ENVIRONMENT=staging-review exec bash "$(dirname "${BASH_SOURCE[0]}")/../fixtures/setup.sh"
