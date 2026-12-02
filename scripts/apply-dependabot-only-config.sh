#!/usr/bin/env bash
# Attach org configuration "Dependabot Only (No Paid GHAS)" (249283) to repositories.
# Uses POST .../attach (not deprecated PUT /vulnerability-alerts).
#
# Requires: gh auth with permission to manage org code security (org admin / security manager).
set -euo pipefail

ORG="${ORG:-aidd-agex}"
CONFIG_ID="${CONFIG_ID:-249283}"
SCOPE="${SCOPE:-all}"   # all | all_without_configurations | selected
DRY_RUN="${DRY_RUN:-0}"

if ! command -v gh >/dev/null; then
  echo "gh CLI required"
  exit 1
fi

body() {
  if [ "$SCOPE" = "selected" ]; then
  if [ -z "${REPO_IDS:-}" ]; then
    echo "SCOPE=selected requires REPO_IDS (comma-separated numeric ids)"
    exit 2
  fi
  jq -n --argjson ids "$(echo "$REPO_IDS" | jq -R 'split(",") | map(tonumber)')" \
    '{scope:"selected", selected_repository_ids: $ids}'
  else
    jq -n --arg scope "$SCOPE" '{scope: $scope}'
  fi
}

echo "POST /orgs/$ORG/code-security/configurations/$CONFIG_ID/attach scope=$SCOPE"
if [ "$DRY_RUN" = "1" ]; then
  body | jq .
  exit 0
fi

code=$(curl -sS -o /tmp/attach.out -w "%{http_code}" -X POST \
  -H "Authorization: Bearer $(gh auth token)" \
  -H "Accept: application/vnd.github+json" \
  -H "X-GitHub-Api-Version: 2022-11-28" \
  "https://api.github.com/orgs/${ORG}/code-security/configurations/${CONFIG_ID}/attach" \
  -d "$(body)")

if [ "$code" = "202" ]; then
  echo "Accepted (202). GitHub applies async; check repos in a few minutes:"
  echo "  gh api repos/${ORG}/REPO/code-security-configuration -q .configuration.dependabot_alerts"
  exit 0
fi

echo "HTTP $code: $(cat /tmp/attach.out)"
exit 1