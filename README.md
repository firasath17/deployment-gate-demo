# Deployment Readiness Gate (Demo)

A working example of the "operational onboarding gate" concept: a GitHub
Actions workflow that blocks a PR from merging unless the change includes a
runbook, alerting config, and a rollback plan — with risk-tiered manual
review layered on top.

This exists so tracking feature readiness doesn't depend on one person
remembering to check — the pipeline enforces it for every team, automatically,
at any scale.

## How it works

1. **`deployment-gate.yml`** — triggers on every PR into `main`. Reads a
   `risk:low` or `risk:high` label off the PR to decide how much scrutiny the
   change needs. No label defaults to high risk (fail-safe).
2. **`check_readiness.sh`** — the actual checklist. Verifies:
   - A `RUNBOOK.md` exists/was updated for any changed service
   - An `alerts.yaml` exists for any new service
   - A `ROLLBACK.md` is present
   - (High-risk only) a `CODEOWNERS` file exists so a human owner is tagged
3. If any check fails, the workflow fails the PR check and posts a summary
   showing exactly what's missing — visible right on the PR, not buried in a
   Slack thread.
4. High-risk changes get routed to required reviewers via CODEOWNERS +
   branch protection rules (GitHub-native, not custom-built) — so the highest
   blast-radius changes still get a human in the loop, while routine changes
   move through self-service.

## Try it yourself

1. Create a new repo (or use a sandbox one) and copy this folder structure in.
2. Enable branch protection on `main` requiring the `Deployment Readiness
   Gate / readiness-check` status check to pass.
3. Add a `CODEOWNERS` file pointing at yourself or a test team.
4. Open a PR that adds a new file under `services/example/` *without* a
   `RUNBOOK.md` — watch the check fail and the report show exactly why.
5. Add the `RUNBOOK.md`, `alerts.yaml`, and a `ROLLBACK.md`, push again —
   watch it pass.
6. Try labeling the PR `risk:high` vs `risk:low` and see the review
   requirement change.

## Why this is worth walking through in an interview

This is a small, concrete version of the exact problem in the question:
*"you can't track every feature manually across many teams."* The answer
isn't better tracking — it's moving the check into the pipeline so it's
enforced structurally. You can describe:

- Why the gate defaults to fail-safe (no label = high risk) rather than
  fail-open
- Why risk-tiering matters — not every change needs the same scrutiny, so
  your team's attention scales with risk, not raw volume
- Why CODEOWNERS + branch protection is used instead of a custom approval
  system — reuse platform-native enforcement rather than building your own
- How this generalizes: swap the three checks for whatever your org's real
  gates are (security scan, SBOM, on-call handoff, etc.)
