#!/usr/bin/env bash
# check_readiness.sh
#
# Enforces the operational onboarding gate: a feature can't merge to main
# unless it has a runbook, alerting hooked up, and a documented rollback plan.
# This is the automated version of a checklist a human used to chase down
# manually — it scales to any number of teams because the pipeline enforces
# it, not a person.

set -euo pipefail

PASSED=true
REPORT="readiness-report.md"
echo "## Deployment Readiness Report" > "$REPORT"
echo "" >> "$REPORT"
echo "Risk tier: **${RISK_TIER:-unknown}**" >> "$REPORT"
echo "" >> "$REPORT"

check() {
  local description="$1"
  local condition="$2"
  if eval "$condition"; then
    echo "- ✅ $description" >> "$REPORT"
  else
    echo "- ❌ $description" >> "$REPORT"
    PASSED=false
  fi
}

# --- Check 1: Runbook exists for this change ---
# Convention: any PR touching /services/<name>/ must include or update
# /services/<name>/RUNBOOK.md in the same PR.
check "Runbook present for changed services" \
  '[ -z "$(git diff --name-only origin/main...HEAD -- "services/*/" | grep -v RUNBOOK.md || true)" ] || \
   git diff --name-only origin/main...HEAD | grep -q "RUNBOOK.md"'

# --- Check 2: Alerting config present ---
# Convention: any new service directory must ship an alerts.yaml.
check "Alerting configuration present" \
  'find services -maxdepth 2 -type d -newer .git 2>/dev/null | xargs -I{} test -f {}/alerts.yaml 2>/dev/null || \
   find services -name "alerts.yaml" | grep -q .'

# --- Check 3: Rollback plan documented ---
# Convention: PR description must include a "## Rollback Plan" section.
# In real usage this would call the GitHub API for the PR body; here it
# checks a local ROLLBACK.md as a stand-in for demo purposes.
check "Rollback plan documented" \
  'find . -name "ROLLBACK.md" -newer .git 2>/dev/null | grep -q . || [ -f ROLLBACK.md ]'

# --- Check 4: High-risk changes require an on-call owner tagged ---
if [ "${RISK_TIER:-high}" = "high" ]; then
  check "On-call owner tagged (CODEOWNERS)" \
    '[ -f CODEOWNERS ] || [ -f .github/CODEOWNERS ]'
fi

echo "" >> "$REPORT"
if [ "$PASSED" = "true" ]; then
  echo "**Result: PASSED** — change meets operational readiness bar." >> "$REPORT"
  echo "passed=true" >> "$GITHUB_OUTPUT"
else
  echo "**Result: FAILED** — one or more readiness checks missing. See above." >> "$REPORT"
  echo "passed=false" >> "$GITHUB_OUTPUT"
fi

cat "$REPORT"
