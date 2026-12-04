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

# See the matching comment in deploy-us-space.sh.
if [ ! -f /deploy/BillBuddySpace.jar ]; then
  echo "ERROR: /deploy/BillBuddySpace.jar not found." >&2
  echo "This usually means target/ was cleaned without rebuilding -- run 'mvn install' from lab05-wan_gateway_conflict-solution/ and retry." >&2
  exit 1
fi

echo "Waiting for emea-manager REST..."
until curl -sf http://emea-manager:9090/api/v3/info > /dev/null 2>&1; do
  echo "  emea-manager not ready, retrying in 5s..."
  sleep 5
done

echo "Deploying EMEA space (BillBuddySpace.jar)..."
already_deployed emea-manager EMEA-space || /opt/gigaspaces/bin/gs.sh --server=emea-manager service deploy \
  --zones=EMEA-space \
  -p localSpaceName=wanSpaceEMEA \
  -p localGatewayName=EMEA \
  -p remoteGatewayName=US \
  EMEA-space /deploy/BillBuddySpace.jar

echo "EMEA space deployment complete. EMEA-gateway is NOT deployed yet -- see"
echo "'docker compose --profile gateway up -d' after feeding both sites."
