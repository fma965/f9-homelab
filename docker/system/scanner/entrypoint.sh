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

announce &

exec /opt/brother/scanner/brscan-skey/brscan-skey -f
