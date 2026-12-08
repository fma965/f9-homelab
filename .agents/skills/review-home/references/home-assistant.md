# Home Assistant

Read the Home Assistant skill guide first. It runs as a container in the cluster, so there is no Supervisor and no apps (add-ons). Background: `docs/home-assistant/` in the private repository.

## Broken things

- `ha_get_system_health` with `repairs,dead_entities,config_check,config_flows,integration_startup,database_usage,zha_network,matter_network,thread_network`.
- Integrations not loaded, retrying or asking to re-authenticate (`ha_get_integration`).
- `ha_get_logs(source="system")`: recurring errors, by count.
- Persistent notifications.
- **`restored` or unavailable does not mean orphaned.** Check the config entry's state first, and group by integration.

## Component updates

Report them; never install or skip one.

- `ha_manage_updates` with `list`, and every `update` entity that is `on`: Core, custom integrations, dashboard cards and themes from the Marketplace (`ha_get_hacs_info`), ESPHome, Zigbee and Matter firmware.
- For each, give the installed and available versions. Read the release notes of custom integrations and cards for breaking changes, and of anything crossing a major version.
- Also report skipped updates, custom repositories that are archived or removed, and components that offer no update entity (say they were not checked).

## Batteries and devices

- Batteries under 20 % (and the battery-low binary sensors).
- Zigbee, Matter, Thread and ESPHome devices unavailable or not reporting for over 24 hours; weak links; Zigbee2MQTT bridge state. Phones, TVs and similar belong on the ignore list.
- Devices that look available but do not answer commands: count failed commands per device over 14 days (Zigbee2MQTT `Publish 'set' ... failed` in VictoriaLogs, and the Matter equivalent).
- Safety devices (smoke, leak, water shut-off, locks, cameras, alarms) that are unavailable are Fix now.

## Automations and scripts

- Disabled, unavailable or failing (`ha_get_automation_traces`, errors and aborted runs).
- References to entities or devices that do not exist (the Spook repairs help). Search by exact entity ID; without the `ha_mcp_tools` component, config search can be incomplete, so say so.
- Enabled automations that have not triggered in 90 days: Worth knowing, since seasonal ones are normal.

## Safety automations and lists

- Every automation that protects the house or its contents (leaks, power cut and restore, UPS, fridge and freezer, doors and locks): enabled, its entities exist, its notification reaches somebody, and its traces show it has worked. One that has never run is **not verified**, not healthy: say how it could be tested.
- Lists that go stale: a socket or plug missing from the "Restore after power cut" label, a new leak sensor or lock missing from its automation or dashboard, a new service with no status-page check.

## Dashboards

Check every storage dashboard (`ha_config_get_dashboard(list_only=True)`). Full configs are large: let them save to a file and extract with a script.

1. Collect every entity ID, including ones inside JavaScript and Jinja templates, `custom_fields`, `triggers_update`, badges and card templates. Note IDs built from fragments (`'sensor.x_' + side`) and resolve them by hand.
2. Test them in one `ha_eval_template` call: `states[id] is none` means it does not exist.
3. Check dashboard resources that fail to load.

A template that reads a missing entity shows `unknown` or a default and raises no error, so this is the only way to find it.

## Energy and heating

- Every statistic the Energy dashboard uses (`ha_manage_energy_prefs` with `get`) exists and is recorded: a sensor excluded from the recorder stays listed and draws nothing.
- Octopus Energy and other tariff data current; gaps in energy statistics; orphaned statistics.
- Thermostats not reaching target, calling for heat for unusually long, or in an unexpected mode; boiler and TRV agreement.
- Power, gas or water use well outside the usual pattern for the time of year, and always-on load or gas burnt with the heating off creeping up.

## Home environment

Use the recorder history, not only the value now.

- Fridge and freezer temperatures out of range or climbing, and their alert automation enabled.
- The comms cupboard and other places with equipment running hot, with the trend.
- Damp: rooms whose humidity stays above about 65 % for days, compared with outside.

## Size

Database size and its largest entities; entities writing far more than their use justifies.
