# TrueNAS and the Docker host

Background: `docs/storage/truenas.md`, `docs/storage/nas-protection.md` and `docs/platform/docker-host.md` in the private repository.

## TrueNAS

- Start with `truenas_inventory` and `truenas_system` (`alerts`, `update_status`, `list_services`, `audit_log` for unexpected changes). Dismissed alerts are not resolved problems.
- Pools: health, errors, capacity (over 80 % is Fix soon, over 90 % Fix now), fragmentation, last scrub.
- Disks: SMART results, temperatures, reallocated or pending sectors, NVMe wear.
- Failed or long-running jobs (`truenas_jobs`).
- Snapshot counts and datasets growing fast; dataset quotas close to full.
- Host memory, CPU, temperatures and cooling from the NAS exporters in Prometheus.
- Shares and exports that are wider than the docs say.

## Docker stacks

The stacks are Compose projects deployed by Doco-CD, **not TrueNAS apps**, so `truenas_apps` returning nothing means nothing.

- Take the expected list from `.doco-cd.yaml` on `origin/main`.
- Check each by what is observable: exporter targets up, Doco-CD metrics and logs, its UniFi client (`NAS: ...`), Gatus, and the apps that call it (VictoriaLogs errors reaching `*.docker.internal`).
- Deploy failures: Doco-CD metrics (`doco_cd_*`) and the deployed revision against `main`.
- Container state itself needs `sudo docker ps` over SSH. If it matters, ask the user to run it; otherwise mark it not checked.

## Cameras

- Frigate: every camera in its config is delivering frames, the detector and GPU are working, recordings are recent, and the recording disk has room. Home Assistant's Frigate sensors are a good source.
- The cameras and doorbell answer the LAN probes.
