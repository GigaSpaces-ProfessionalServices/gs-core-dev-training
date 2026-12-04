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

# See the matching comment in deploy-us.sh.
if [ ! -f /deploy/BillBuddySpaceEMEA.jar ]; then
  echo "ERROR: /deploy/BillBuddySpaceEMEA.jar not found." >&2
  echo "This usually means target/ was cleaned without rebuilding -- run 'mvn install' from wan-active-passive-topology/ and retry." >&2
  exit 1
fi
if [ ! -f /deploy/BillBuddyGatewayEMEA.jar ]; then
  echo "ERROR: /deploy/BillBuddyGatewayEMEA.jar not found." >&2
  echo "This usually means target/ was cleaned without rebuilding -- run 'mvn install' from wan-active-passive-topology/ and retry." >&2
  exit 1
fi

echo "Waiting for emea-manager REST..."
until curl -sf http://emea-manager:9090/api/v3/info > /dev/null 2>&1; do
  echo "  emea-manager not ready, retrying in 5s..."
  sleep 5
done

echo "Deploying EMEA space (BillBuddySpaceEMEA.jar)..."
already_deployed emea-manager EMEA-space || /opt/gigaspaces/bin/gs.sh --server=emea-manager service deploy \
  --zones=EMEA-space \
  EMEA-space /deploy/BillBuddySpaceEMEA.jar

echo "Deploying EMEA gateway (BillBuddyGatewayEMEA.jar)..."
already_deployed emea-manager EMEA-gateway || /opt/gigaspaces/bin/gs.sh --server=emea-manager service deploy \
  --zones=EMEA-gateway \
  EMEA-gateway /deploy/BillBuddyGatewayEMEA.jar

echo "EMEA deployment complete."
