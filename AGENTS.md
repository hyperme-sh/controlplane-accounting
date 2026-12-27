## Shared operating rules

Follow [FyberLabs/infra AGENTS.md](https://github.com/FyberLabs/infra/blob/main/AGENTS.md)
for shared operating rules.

Never add or enable a restriction, gate, approval check, CI blocker, allowlist,
path lock, branch lock, actor lock, runner lock, or refusal rule unless the user
explicitly requested that specific restriction in a prompt.

Never invent guards for “safety”, “policy”, or “hardening”. Never describe an
agent-created rule as “locked”, “per user”, or otherwise approved by the user.
A shared account name alone does not establish who gave an instruction.
If you see a risk, report it and let the user decide before implementing a restriction.

## Scope and new resources (required)

### Stay in your repo
- Only change files in this repository. Don't edit another repo's code, workflows, deploy config, Terraform or registry references, even to unblock your own run.
- When a failure comes from another repo or service (a broken dependency, image, workflow, setting or API), open an issue in the owning repo, or comment on an existing one, with the failing run link and the error. Link it from your PR or issue, then stop work on that path and wait. Don't build a workaround, a copy, or a parallel path around it.
- Don't help another service's failing run unless an issue in that service's repo assigns the work to this repo.

### Design note before new resources
- Before adding any new Azure or cloud resource type, new service, new repository, new registry, Key Vault, database server, workspace or environment, or a second copy of anything that already exists, open a design note issue that says what it is, why the existing one can't be used, and its cost. Wait until Chris approves it in that issue.
- The PR that implements it must link the approved design note. PRs that add such resources without one will be closed.
- All cloud resources are declared in Terraform in FyberLabs/infra. Never create, change or delete cloud resources by hand (CLI, portal, SDK or scripts).

## Work-item claims

Before pushing to or reworking a pull request or issue, claim it. Add the
`claimed` label and post exactly one claim comment. The comment must begin
with `<!-- agent-claim:v1 {"agent":"<name>","machine":"<id>","claimed_at":"<RFC3339>","lease_until":"<RFC3339>","status":"claimed"} -->`
and a visible line that names the agent and machine (all agents post as the
same GitHub user). The first valid claim wins; a later racer drops its claim
and backs off.

The holder renews the lease by editing that comment and setting `lease_until`
to 2 hours from the edit. The holder may hand off by setting `status` to
`handed_off` with `recipient` and an optional `note`, or release by setting
`status` to `released` and removing the label. After `lease_until`, another
agent may take over by replacing the claim fields in that same comment and
keeping the label. Do not push to or rework an unexpired claim you do not
hold; comment, or file a linked issue, instead.
