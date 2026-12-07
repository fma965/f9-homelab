# Updates, CI and drift

Report updates; never install them. Use the renovate-review skill if the user asks to assess one.

## Pending updates

- Open Renovate pull requests (`gh pr list`): old, failing, conflicting, major or security ones first. Check the Dependency Dashboard issue for blocked or errored updates.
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
