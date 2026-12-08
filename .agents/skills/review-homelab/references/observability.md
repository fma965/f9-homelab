# Observability: alerts, logs, certificates, DNS, Cloudflare, mail, power

Background: `docs/platform/observability.md` in the private repository. Find datasource UIDs with the Grafana connector; do not hard-code them.

## Alerts

- Firing now: `ALERTS{alertstate="firing"}`. `Watchdog` and `InfoInhibitor` are expected.
- History: what fired repeatedly or flapped in the last 7 days (`count_over_time(ALERTS{alertstate="firing"}[7d])`).
- Silences: Alertmanager and `kubectl get silences -A`. Report ones that are old, broad or hiding a live problem.
- Blind spots: `up == 0`, `probe_success == 0`, rules in error or no-data. Something broken that raised no alert is its own finding.
- Gatus: `gatus_results_endpoint_success == 0`.

## Logs

VictoriaLogs, last 24 hours compared with the previous 7 days.

- A bare search for "error" is dominated by chatty components. Group with `stats by (kubernetes.pod_namespace, kubernetes.container_name)`, then read samples from anything new or sharply up.
- Look for panics, crash loops, authentication failures, disk and I/O errors, and certificate or DNS failures.
- Confirm the collector is still shipping: a namespace that has gone silent is not a healthy one.

## Certificates and DNS

- `certmanager_certificate_expiration_timestamp_seconds`: anything under 21 days, and Certificates not `Ready`.
- ExternalDNS (Cloudflare and UniFi) logs for failed or repeating changes; CoreDNS errors.

## Cloudflare and mail

- Tunnel pods healthy and connected. With the Cloudflare connector signed in: tunnel status, DNS records that point at nothing, security events and rule changes.
- SMTP relay logs: rejected or deferred mail, authentication failures.

## Renewals and bills

- Domain registrations and any paid service the house depends on (DNS, off-site storage, mail, monitoring): the renewal date, and whether it renews by itself.
- Payment methods about to expire. What no tool can see is _not checked_: say which, so the owner can look.

## Power

- UPS through `snmp-exporter`: `upsBasicBatteryStatus`, `upsBasicOutputStatus`, `upsAdvBatteryCapacity`, runtime remaining and replace-battery indicator, plus transfers to battery in the last 30 days.
- TrueNAS UPS alerts say the same from the NAS side.
