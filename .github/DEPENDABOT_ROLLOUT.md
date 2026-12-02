# Dependabot alerts for private repos (`aidd-agex`)

Org **enforced** default is **Disabled** (no alerts). Repos cannot self-enable.

Use org configuration **Dependabot Only (No Paid GHAS)** (id `249283`).

**Org owner:** [Security configurations](https://github.com/organizations/aidd-agex/settings/security_products/configurations) → assign all repos + set as default for new repos.

**Bulk script:** `scripts/apply-dependabot-only-config.sh` (requires org-owner `gh auth`).

Department admins without org-owner: ask org owner; API returns 404/422 when enforced Disabled applies.