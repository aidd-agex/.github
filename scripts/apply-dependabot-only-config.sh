#!/usr/bin/env bash
# Assign all aidd-agex repos to org code security configuration
# "Dependabot Only (No Paid GHAS)" (configuration id 249283).
#
# Requires: gh CLI, org owner (or security config manager). Fails on enforced "Disabled" default otherwise.
set -euo pipefail

ORG="${ORG:-aidd-agex}"
CONFIG_ID="${CONFIG_ID:-249283}"
DRY_RUN="${DRY_RUN:-0}"
BATCH_SIZE="${BATCH_SIZE:-50}"

ids=()
while IFS= read -r id; do
  [ -n "$id" ] && ids+=("$id")
done < <(gh repo list "$ORG" --limit 1000 --json id -q '.[].id')

total=${#ids[@]}
echo "Repositories in $ORG: $total"
echo "Target configuration id: $CONFIG_ID"

if [ "$total" -eq 0 ]; then
  echo "No repositories listed; aborting."
  exit 1
fi

if [ "$DRY_RUN" = "1" ]; then
  echo "DRY_RUN=1 — would assign ${total} repo(s)."
  exit 0
fi

i=0
while [ "$i" -lt "$total" ]; do
  batch=("${ids[@]:i:BATCH_SIZE}")
  json=$(printf '%s\n' "${batch[@]}" | jq -R 'tonumber' | jq -s '{repository_ids: .}')
  echo "Assigning repos $((i + 1))-$((i + ${#batch[@]})) of $total ..."
  gh api -X POST "/orgs/${ORG}/code-security/configurations/${CONFIG_ID}/repositories" --input - <<<"$json"
  i=$((i + BATCH_SIZE))
done

echo "Done. Verify: gh api repos/${ORG}/REPO/code-security-configuration -q .configuration.dependabot_alerts"