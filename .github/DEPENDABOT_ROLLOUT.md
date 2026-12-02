# Dependabot alerts for private repos (`aidd-agex`)

Org **enforced** default is **Disabled** (no alerts). Repos cannot self-enable.

Use org configuration **Dependabot Only (No Paid GHAS)** (id `249283`).

**Org owner:** [Security configurations](https://github.com/organizations/aidd-agex/settings/security_products/configurations) → assign all repos + set as default for new repos.

**Bulk (correct API):**

```bash
curl -sS -X POST \
  -H "Authorization: Bearer $(gh auth token)" \
  -H "Accept: application/vnd.github+json" \
  -H "X-GitHub-Api-Version: 2022-11-28" \
  "https://api.github.com/orgs/aidd-agex/code-security/configurations/249283/attach" \
  -d '{"scope":"all"}'
# → 202 Accepted (async); not PUT .../vulnerability-alerts (422 on enforced config).
```

Or: `SCOPE=all ./scripts/apply-dependabot-only-config.sh`