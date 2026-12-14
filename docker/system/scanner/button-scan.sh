#!/bin/bash
# Run by brscan-skey when the scanner's Scan button is pressed.
# $1 is the device name brscan-skey reports, which uses different USB bus numbers
# from SANE (brscan-skey says bus3, scanimage only opens bus6), so look the
# scanner up with SANE instead and only fall back to $1 if that finds nothing.
set -uo pipefail

OUT=${OUT:-/output}
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

# Ignore button presses while a scan is already running
exec 9>/tmp/button-scan.lock
flock -n 9 || exit 0

cd "$WORK" || exit 1

# Tell Home Assistant how the press went (topic scanner/scan, JSON). Never lets a broker
# problem fail the scan: the message is best effort.
MQTT_HOST=${MQTT_HOST:-mosquitto.f9.casa}
# pub TOPIC PAYLOAD [-r]: the retained topics hold the last result for the Home Assistant sensors.
pub() {
  mosquitto_pub -h "$MQTT_HOST" -u "${MQTT_USERNAME:-}" -P "${MQTT_PASSWORD:-}" \
    -t "$1" -q 1 -m "$2" ${3:+"$3"} >/dev/null 2>&1 || true
}
# notify JSON: the event (not retained, so a Home Assistant restart does not replay it) and the last result.
notify() {
  pub scanner/scan "$1"
  pub scanner/state "$1" -r
}

# The scanner sleeps and drops off USB: the first lookup after a quiet spell finds nothing and wakes it,
# so try a few times before falling back to the name brscan-skey gives.
DEVICE=
for _ in 1 2 3 4 5; do
  DEVICE=$(scanimage -L 2>/dev/null | sed -n "s/^device .\(brother5:[^']*\).*/\1/p" | head -1)
  [ -n "$DEVICE" ] && break
  sleep 2
done
DEVICE=${DEVICE:-${1:-}}

# scanimage exits non-zero once the feeder runs out of paper, which is expected
scanimage -d "$DEVICE" \
  --source "Automatic Document Feeder(left aligned,Duplex)" \
  --resolution 300 \
  --mode "24bit Color[Fast]" \
  --AutoDocumentSize=yes \
  --AutoDeskew=yes \
  --SkipBlankPage=yes \
  --format=tiff \
  --batch="page-%04d.tif" 2>scan.err
cat scan.err >&2

# Drop empty or truncated pages from failed scans
find . -name 'page-*.tif' -size -1k -delete

if ! ls page-*.tif >/dev/null 2>&1; then
  echo "No pages scanned"
  # The reason is the scanner's own error, for example "Document feeder jammed"
  reason=$(sed -n 's/^scanimage: sane_[a-z_]*: //p' scan.err | grep -v 'out of documents' | head -1)
  # The scanner reports a page longer than the driver's 14 in (355.6 mm) limit as a jam too
  case "$reason" in
    *"feeder jammed"*) reason="Feeder jam, or the page is too long. Check nothing is stuck and the page is under 14 in (35 cm). Fold a long receipt and scan it in parts" ;;
  esac
  notify "{\"event_type\":\"failed\",\"status\":\"failed\",\"pages\":0,\"reason\":\"${reason:-No pages scanned}\",\"time\":\"$(date -Iseconds)\"}"
  exit 0
fi

tifs=(page-*.tif)
pages=${#tifs[@]}
if ! convert page-*.tif -compress jpeg -quality 85 scan.pdf; then
  echo "PDF conversion failed"
  notify '{"event_type":"failed","status":"failed","pages":'"$pages"',"reason":"The scan could not be turned into a PDF","time":"'"$(date -Iseconds)"'"}'
  exit 0
fi

# Write under a temporary name first so Paperless never picks up a partial file
name="scan-$(date +%Y-%m-%d-%H%M%S).pdf"
mv scan.pdf "$OUT/.$name"
mv "$OUT/.$name" "$OUT/$name"
echo "$OUT/$name is created."
pub scanner/last_file "$name" -r
notify '{"event_type":"saved","status":"ok","pages":'"$pages"',"file":"'"$name"'","time":"'"$(date -Iseconds)"'"}'
