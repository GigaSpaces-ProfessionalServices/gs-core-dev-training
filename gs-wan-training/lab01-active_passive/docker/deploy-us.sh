#!/usr/bin/env bash
set -e

# Feeders depend_on this one-shot deployer, so "docker compose run <feeder>"
# (and any later "docker compose up") starts it again. Skip PUs that are
# already deployed instead of failing with "Locked#423".
already_deployed() {
  if /opt/gigaspaces/bin/gs.sh --server="$1" pu info "$2" > /dev/null 2>&1; then
    echo "$2 is already deployed - skipping."
    return 0
  fi
  return 1
}

# Guard against a real bug hit in the active-active topology: if target/ was
# cleaned and docker compose started before a rebuild, Docker silently
# auto-creates the missing bind-mount source as an empty root-owned directory
# instead of erroring, and gs.sh will happily zip that empty directory into a
# valid-but-empty deploy artifact. Fail loudly here instead.
if [ ! -f /deploy/BillBuddySpaceUS.jar ]; then
  echo "ERROR: /deploy/BillBuddySpaceUS.jar not found." >&2
  echo "This usually means target/ was cleaned without rebuilding -- run 'mvn install' from wan-active-passive-topology/ and retry." >&2
  exit 1
fi
if [ ! -f /deploy/BillBuddyGatewayUS.jar ]; then
  echo "ERROR: /deploy/BillBuddyGatewayUS.jar not found." >&2
  echo "This usually means target/ was cleaned without rebuilding -- run 'mvn install' from wan-active-passive-topology/ and retry." >&2
  exit 1
fi

echo "Waiting for us-manager REST..."
until curl -sf http://us-manager:9090/api/v3/info > /dev/null 2>&1; do
  echo "  us-manager not ready, retrying in 5s..."
  sleep 5
done

echo "Deploying US space (BillBuddySpaceUS.jar)..."
already_deployed us-manager US-space || /opt/gigaspaces/bin/gs.sh --server=us-manager service deploy \
  --zones=US-space \
  US-space /deploy/BillBuddySpaceUS.jar

echo "Deploying US gateway (BillBuddyGatewayUS.jar)..."
already_deployed us-manager US-gateway || /opt/gigaspaces/bin/gs.sh --server=us-manager service deploy \
  --zones=US-gateway \
  US-gateway /deploy/BillBuddyGatewayUS.jar

echo "US deployment complete."
