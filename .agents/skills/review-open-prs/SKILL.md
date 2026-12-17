---
name: review-open-prs
description: Use when asked to review, triage or sort the open pull requests in f9-homelab and f9-homelab-docs, "which PRs are safe to merge", "what can I merge today", or to get merge order and gh pr merge commands in batches. Classifies every open PR as Safe, Maybe safe, Needs planning or Blocked, with evidence, and prints merge commands without running them.
---

# Triage the open PRs in f9-homelab and f9-homelab-docs

Answer one question per PR: **can it be merged now, and if not, what has to happen first?** Merging a `kubernetes/` change lets Flux reconcile it soon after, and Doco-CD redeploys `docker/` stacks from `main`, so a merge is a deployment. This skill supplements `.agents/skills/renovate-review/SKILL.md` and `.agents/instructions/pr-review.instructions.md`; `AGENTS.md` remains authoritative.

**Read-only.** Do not merge, close, comment, label, rebase, approve, apply, reconcile or restart anything. Print `gh pr merge` commands for the user to run; never run them. A server-side dry run or read-only cluster query is fine when cluster access exists.

## 1. Collect

Both repositories, open PRs only (the docs checkout is normally `../f9-homelab-docs`; its remote is `fma965/f9-homelab-docs`):

```sh
gh pr list -R fma965/f9-homelab      --state open --limit 200 --json number,title,author,labels,isDraft,mergeable,mergeStateStatus,reviewDecision,updatedAt,headRefName,baseRefName,statusCheckRollup,files
gh pr list -R fma965/f9-homelab-docs --state open --limit 200 --json number,title,author,labels,isDraft,mergeable,mergeStateStatus,reviewDecision,updatedAt,headRefName,baseRefName,statusCheckRollup,files
```

If the docs list is empty, say so in one line. Docs normally go straight to `main` without a pull request, so an open docs PR is unusual: read why.

Group by what changes, not by number: same app, same chart, same Renovate group (`talos`, `kubernetes`, `rook-ceph`, `flux-operator`, `intel-device-plugins`, `mise tools` and so on, see `.renovaterc.json5`) and same file. PRs touching the same file will conflict once one lands.

## 2. Fast triage (every PR)

From the metadata and the file list, note per PR:

- **State:** draft, conflicting (`mergeable`), behind `main`, review requested or changes requested, CI pending or failing (`Flate - Test`, `Image Check`, `renovate/stability-days`, zizmor, Talos workflow). A pending `renovate/stability-days` means Renovate's own release-age wait is not over.
- **Kind and footprint:** container digest only, container tag, OCI chart tag, `app-template` bump (fans out to every app on it), HelmRelease values, Talos or Kubernetes, GitHub Action, mise tool, Docker Compose stack, docs-only, or a human feature PR.
- **Why it is still open if it should auto-merge** (`automerge` rules in `.renovaterc.json5`): failing or pending check, conflict, stability days, or an update type that is deliberately manual. Say which.
- For a human-authored PR, confirm it is not already merged or closed before saying anything about it, and follow `.agents/instructions/pr-review.instructions.md`.

## 3. Deep-check (only where triage does not make it trivially safe)

A PR is **trivially safe** only if it is a digest-only refresh with an unchanged repository and tag, CI is green, and nothing in step 5 applies. Everything else gets evidence:

- **Rendered impact.** CI already runs `flate test all` on every PR: read its result with `gh pr checks <n>` and never run `flate test` locally. Do not run `flate diff` locally by default either, because it is CPU-heavy and never across many PRs: `gh pr diff <n>` shows the change for digest, tag and chart-tag bumps. Run it for one PR at a time, sequentially and under `nice`, only when the file diff cannot show the fan-out (a shared component or an `app-template` change), and say that you did. Otherwise the rendered impact is **unverified**, never "safe". Search `talos/` and `docker/` too when the dependency can appear there.
- **Upstream evidence** for charts and images, per the renovate-review skill: release notes, `crane config` on old and new, source compare. Chart `appVersion` changes need the application's release notes as well. Digest-only refreshes need consistent revision and created metadata and `linux/amd64`.
- **Consumers** of anything removed or renamed: `CiliumNetworkPolicy` selectors and ports, ServiceMonitors, alerts, HTTPRoutes and gateway `SecurityPolicy`s, `dependsOn`, `postRenderers`, service DNS names.
- **Docs repository PRs:** run `mkdocs build --strict` in a temporary worktree (do not disturb the checkout), check each page ends with a "Last verified" and a "Source of truth" line, that it states current state only, and that nothing private from there is copied into this repository or the reverse.

Do not claim a command ran or a source was read unless it did. Do not invent a breaking change with no consumer here; a documented repository convention is not a finding.

## 4. Verdict buckets

| Bucket             | Meaning                                                                                                                                                                                                                                                                                 |
| ------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Safe**           | CI green, mergeable, render read and unremarkable (or a digest-only refresh with consistent metadata), no consumer affected, no step-5 trigger.                                                                                                                                         |
| **Maybe safe**     | Probably fine but one thing is unverified or mild: a minor bump with thin release notes, an `app-template` or shared-component bump that renders cleanly, a pending stability-days check, an unreachable upstream source, or a service that restarts. Say exactly what would settle it. |
| **Needs planning** | Do it deliberately, not in a batch: a window, an ordering, a backup first, a manual step, or watching it after. See step 5.                                                                                                                                                             |
| **Blocked**        | Cannot merge as is: failing CI, conflict, draft, changes requested, an unmet prerequisite, a render error, or superseded by another PR (say which).                                                                                                                                     |

When evidence is missing the verdict is the more cautious bucket, with **Unknown / needs verification** named. Never promote a PR to Safe on an absence of evidence.

## 5. Always Needs planning (unless proven to affect nothing)

- Talos, Kubernetes (kubelet and control-plane images), `talos` CLI or installer changes: verify the Kubernetes version against the published Talos support matrix and cite it; node upgrade order and one-node-at-a-time apply.
- Rook-Ceph, CloudNativePG (`postgres18`, `hass-postgres`), kopiur, Dragonfly operator, Cilium, Envoy Gateway, External Secrets, Flux Operator: data-path, network or secrets-path components.
- Anything touching persistent volumes, backup policy, NFS mounts, resource renames, immutable fields, or Flux `prune` or `suspend`. A change to NFS probe or mount behavior can scale apps to zero.
- Exposure or policy changes: a route moved to `envoy-external`, a missing Pocket ID login or API-key policy, relaxed `securityContext`, new capabilities, a Pod Security change, a new or changed `CiliumNetworkPolicy` (needs a Hubble drop check after).
- A `docker/` stack removal or directory rename (Doco-CD removes the stack).
- A major version bump, a `0.x` minor bump, or a one-way migration.
- A PR that is a major change under `AGENTS.md` also needs the private technical documentation updated after it merges: name the pages. A dependency bump needs none.

## 6. Report

Lead with the answer, then evidence.

1. **Summary table**, one row per PR, sorted by bucket (Safe, Maybe safe, Needs planning, Blocked): repo, `#number`, short title, bucket, one-line reason. Include counts only as computed from the list you printed.
2. **Per-PR notes** for everything not Safe: what changes on deploy, the evidence read, what is unverified, and what would move it up a bucket. Safe digest refreshes get one line each, grouped.
3. **Merge order and batches.** Safe PRs only, in batches of at most five, independent within a batch (no shared file, chart or app). Order lowest blast radius first. Between batches: wait for Flux to reconcile and check that the affected Kustomizations and HelmReleases are Ready (a read-only `flux get` or the Flux MCP tools), because each merge makes later Renovate branches stale and may need a rebase. Put Maybe safe PRs in their own later batch with the check that settles each, and give Needs planning PRs no batch, only a short plan (prerequisite, order, how to watch it, rollback). Docs PRs go in their own batch after the change they describe.
4. **Commands**, copy-pasteable per batch, never executed by you:

    ```sh
    # Batch 1: <what, why independent>
    gh pr merge 3025 -R fma965/f9-homelab --squash
    gh pr merge 3026 -R fma965/f9-homelab --squash
    ```

    Squash is the repository's default method. Do not add `--admin` (it bypasses required checks) or `--auto` unless asked. `gh pr merge` fails on a PR that is already closed, so it is safe to re-run, but list the PRs again just before the user merges: a PR that merged meanwhile, or whose base moved, changes the answer.

5. **Gaps:** which checks could not run (crane, cluster, network) and where the render was not read, stated plainly, and which verdicts depend on them.

Keep it compact: the table and batches matter most, the notes only where a decision is needed. This repository is public: do not put internal IP plans, firewall details or weaknesses in anything you write to it; the report is for the conversation, not a commit.
