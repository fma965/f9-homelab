# Security and exposure

Background: `docs/security/` in the private repository (exposure map, risk register, accepted risks). This is a review of this house's own systems from the inside: do not scan or probe anything outside it.

## Exposure

- Routes on `envoy-external` against the exposure map. Each public route has a login (its own, `oidc`, or an API key for MCP) or is documented as public. A new or undocumented one is Fix now.
- UniFi port forwards, UPnP, and firewall policies against `docs/network/firewall.md`; policies that are disabled, temporary or broader than documented, including ones toggled from Home Assistant.
- NAS shares, API keys and services against the docs.

## Access and events

- Unknown or unexpected clients on the network, especially on management, server and camera networks.
- CrowdSec bans and alerts; repeated login failures in Pocket ID, Home Assistant, TrueNAS and gateway logs.
- Expiring or over-broad API tokens, deploy keys and certificates (names, scopes and dates only).
- Home Assistant: public files under `/local/`, long-unused users or tokens, exposure to voice assistants of locks, alarms and covers.

## Workloads and repository

- Pods running as root, privileged or outside the Pod Security level, compared with what `AGENTS.md` allows.
- New `Policy denied` drops, and pods without the network policy the convention expects.
- GitHub: open secret-scanning and Dependabot alerts, workflow permissions (`gh api`, read only).

## Risk register

Every open risk is re-checked on each full review (see step 3 of the skill); this area takes the security ones and any no other area owns. List new risks as proposed entries and resolved ones as proposed closures; do not edit the register.
