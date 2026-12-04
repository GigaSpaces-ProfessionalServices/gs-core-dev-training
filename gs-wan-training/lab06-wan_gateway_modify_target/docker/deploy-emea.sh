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
if [ ! -f /deploy/BillBuddySpace.jar ]; then
  echo "ERROR: /deploy/BillBuddySpace.jar not found." >&2
  echo "This usually means target/ was cleaned without rebuilding -- run 'mvn install' from lab06-wan_gateway_modify_target/ and retry." >&2
  exit 1
fi
if [ ! -f /deploy/BillBuddyGateway.jar ]; then
  echo "ERROR: /deploy/BillBuddyGateway.jar not found." >&2
  echo "This usually means target/ was cleaned without rebuilding -- run 'mvn install' from lab06-wan_gateway_modify_target/ and retry." >&2
  exit 1
fi

echo "Waiting for emea-manager REST..."
until curl -sf http://emea-manager:9090/api/v3/info > /dev/null 2>&1; do
  echo "  emea-manager not ready, retrying in 5s..."
  sleep 5
done

echo "Deploying EMEA space (BillBuddySpace.jar, no gateway targets configured yet)..."
already_deployed emea-manager EMEA-space || /opt/gigaspaces/bin/gs.sh --server=emea-manager service deploy \
  --zones=EMEA-space \
  -p localSpaceName=wanSpaceEMEA \
  -p localGatewayName=EMEA \
  EMEA-space /deploy/BillBuddySpace.jar

echo "Deploying EMEA gateway (BillBuddyGateway.jar, delegator+sink connected to US)..."
already_deployed emea-manager EMEA-gateway || /opt/gigaspaces/bin/gs.sh --server=emea-manager service deploy \
  --zones=EMEA-gateway \
  -p localGatewayName=EMEA \
  -p remoteGatewayName=US \
  -p localSpaceUrl=jini://*/*/wanSpaceEMEA \
  -p requiresBootstrap=false \
  -p localLookupHost=emea-gateway-gsc \
  -p localLookupPort=4174 \
  -p localCommunicationPort=8201 \
  -p remoteLookupHost=us-gateway-gsc \
  -p remoteLookupPort=4174 \
  -p remoteCommunicationPort=8201 \
  EMEA-gateway /deploy/BillBuddyGateway.jar

echo "EMEA deployment complete. The gateway is connected to US, but wanSpaceEMEA"
echo "has no active outbound gateway target either -- this lab only ever adds/removes"
echo "the US-to-EMEA direction, EMEA's own target list is never touched."
