# Updates, pull requests, CI and drift

Report updates and pull requests; never install or merge anything.

## Open pull requests

Assess **every** open pull request of this repository (`gh pr list`), Renovate's and our own. Read each diff and its checks. For Renovate follow the renovate-review skill, and for the rest `.agents/instructions/pr-review.instructions.md`. Upstream notes you could not read make the verdict _unverified_, not safe.

Give each one:

| Urgency        | Meaning                                                                      |
| -------------- | ---------------------------------------------------------------------------- |
| **Merge now**  | Fixes a security problem, an outage, data at risk or something about to fail |
| **Merge soon** | A fix or update worth having, with no known problem                          |
| **Whenever**   | Cosmetic or tooling only                                                     |
| **Hold**       | Do not merge yet: say what it is waiting for                                 |
| **Close**      | Superseded or no longer wanted                                               |

- The reason to merge or not, in plain words: what changes on deployment, what restarts, what cannot be rolled back and what to check afterwards.
- The command for the user to run, `gh pr merge <number> --squash`, for those that are ready. None for **Hold** or **Close**. Never run it yourself.
- The order, when it matters: what to merge on its own, what depends on another pull request and what to avoid near the nightly backups.

## Pending updates

- The Dependency Dashboard issue: blocked or errored updates.
- TrueNAS, UniFi (devices and applications), Talos and Kubernetes support windows.
- Home Assistant: the Component updates section of [home-assistant.md](home-assistant.md).
- Announced breaking changes or deprecations that this setup uses.

## CI and automation

- `gh run list` for both repositories: failing or disabled workflows, scheduled ones that stopped running (Renovate in particular).
- Doco-CD deploys and tuppr upgrades succeeding (see [nas.md](nas.md) and [platform.md](platform.md)).

## Drift

- Live resources not managed by Flux that should be (compare labels), suspended objects, manual changes.
- `.doco-cd.yaml` against the directories under `docker/`.
- Documentation against reality: apps and routes missing from or lingering in the private docs; "Last verified" dates over 90 days old.
- Leftover local branches and worktrees only when they hold unmerged work.
