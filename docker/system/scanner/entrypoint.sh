#!/bin/bash
# Announce the scanner to Home Assistant (MQTT discovery), then run the Scan-button watcher.
# The announcement is retained and retried in the background, so a broker that is down at start-up
# never delays or breaks the Scan button.
set -u

MQTT_HOST=${MQTT_HOST:-mosquitto.f9.casa}

announce() {
  local payload
  payload=$(cat <<'JSON'
{
  "dev": {
    "ids": "scanbutton",
    "name": "Brother DS-740D",
    "mf": "Brother",
    "mdl": "DS-740D"
  },
  "o": { "name": "scanbutton" },
  "cmps": {
    "last_scan": {
      "p": "sensor",
      "name": "Last scan",
      "unique_id": "scanbutton_last_scan",
      "device_class": "timestamp",
      "state_topic": "scanner/state",
      "value_template": "{{ value_json.time }}",
      "json_attributes_topic": "scanner/state"
    },
    "last_result": {
      "p": "sensor",
      "name": "Last result",
      "unique_id": "scanbutton_last_result",
      "state_topic": "scanner/state",
      "value_template": "{{ 'Saved' if value_json.status == 'ok' else 'Failed' }}",
      "json_attributes_topic": "scanner/state"
    },
    "last_file": {
      "p": "sensor",
      "name": "Last file",
      "unique_id": "scanbutton_last_file",
      "icon": "mdi:file-pdf-box",
      "state_topic": "scanner/last_file"
    },
    "scan": {
      "p": "event",
      "name": "Scan",
      "unique_id": "scanbutton_scan",
      "state_topic": "scanner/scan",
      "event_types": ["saved", "failed"]
    },
    "scan_button": {
      "p": "binary_sensor",
      "name": "Scan button",
      "unique_id": "scanbutton_running",
      "device_class": "running",
      "entity_category": "diagnostic",
      "state_topic": "scanner/running",
      "expire_after": 180
    }
  }
}
JSON
)
  for _ in 1 2 3 4 5 6; do
    mosquitto_pub -h "$MQTT_HOST" -u "${MQTT_USERNAME:-}" -P "${MQTT_PASSWORD:-}" \
      -t homeassistant/device/scanbutton/config -q 1 -r -m "$payload" >/dev/null 2>&1 && return 0
    sleep 10
  done
  echo "Could not announce the scanner to Home Assistant (broker unreachable or login refused)"
}

# Say once a minute that the watcher is running. It is PID 1, so the container and this loop end with it, and
# Home Assistant marks the entity unavailable after three minutes without a message (expire_after). Not retained,
# so an old message is never taken for a new one. It says nothing about the scanner, which drops off USB when idle.
heartbeat() {
  while true; do
    mosquitto_pub -h "$MQTT_HOST" -u "${MQTT_USERNAME:-}" -P "${MQTT_PASSWORD:-}" \
      -t scanner/running -q 1 -m ON >/dev/null 2>&1
    sleep 60
  done
}

announce &
heartbeat &

exec /opt/brother/scanner/brscan-skey/brscan-skey -f
