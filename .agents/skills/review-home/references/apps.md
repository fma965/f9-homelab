# Household apps, Paperless and media

The app list is `kubernetes/apps/` on `origin/main`.

## Are the apps usable?

- Gatus results and gateway error rates and latency per route over 7 days.
- Housemate guides (`docs/guides/`, served by the `help` app): addresses, app names and steps still match how things work. Report wrong or missing guides.
- A healthy pod is not enough: look for upstream, database and login errors in each app's logs.
- The housemate guides (`docs/guides/`) still describe services that exist.

## Paperless

- `paperless_list_tasks` with `status: failure`, `acknowledged: false`. An old failure may already be resolved: check before reporting.
- Mail accounts and rules still processing; documents stuck in the inbox folder; scanner and consume path working.
- Never open or quote document contents for this review.

## Media pipeline

There is no connector for these apps: use their logs, Prometheus and Kubernetes. Do not extract API keys to call them.

- Sonarr, Radarr, Prowlarr: indexer and download-client errors, import failures, health warnings.
- qBittorrent, SABnzbd, JDownloader: stuck or failing downloads, VPN path up, disk space on the download and library datasets.
- Jellyfin and Seerr: playback and transcode errors, GPU in use for transcoding, library scans completing.
- Recyclarr's last run succeeded. Tdarr is working or idle, not looping on failures.

## Other

Immich jobs (thumbnails, machine learning) not backing up, and its integrity report (files missing from disk, files it does not know about); Bambuddy, Obico and the 3D printer reachable; MCP servers behind Agent Gateway answering.
