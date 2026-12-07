# UniFi network

Use the UniFi connector. Find tools with `unifi_tool_index` (filter by category or search: the full index is very large) and run them with `unifi_execute` or `unifi_batch`. Use only `list_` and `get_` tools. Background: `docs/network/` in the private repository.

- Devices: all adopted devices online; uptime that reveals unexplained reboots; firmware updates and end-of-life models; CPU, memory, temperature; PoE budget.
- Switching: ports with errors or drops, flapping links, ports negotiating below their capability, especially to the nodes, NAS and access points.
- Wi-Fi: channel use and interference, retries, poor-signal or often-disconnecting clients, rogue access points from existing scan results.
- WAN: health, outages and latency, last speed test result (do not start one).
- VPN: servers and clients up; the VPN probes in Prometheus.
- Events and alarms for the last 7 days; IPS and threat events.
- Auto-upgrade and auto-backup settings, and the newest backup's age.
- DNS records that point at addresses nothing holds.
