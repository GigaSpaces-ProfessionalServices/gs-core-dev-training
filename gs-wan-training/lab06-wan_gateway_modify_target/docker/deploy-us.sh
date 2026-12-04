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

# Guard against a real bug hit while validating an earlier lab in this set: if
# target/ was cleaned and docker compose started before a rebuild, Docker
# silently auto-creates the missing bind-mount source as an empty root-owned
# directory instead of erroring, and gs.sh will happily zip that empty
# directory into a valid-but-empty deploy artifact. Fail loudly here instead.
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

echo "Waiting for us-manager REST..."
until curl -sf http://us-manager:9090/api/v3/info > /dev/null 2>&1; do
  echo "  us-manager not ready, retrying in 5s..."
  sleep 5
done

echo "Deploying US space (BillBuddySpace.jar, no gateway targets configured yet)..."
already_deployed us-manager US-space || /opt/gigaspaces/bin/gs.sh --server=us-manager service deploy \
  --zones=US-space \
  -p localSpaceName=wanSpaceUS \
  -p localGatewayName=US \
  US-space /deploy/BillBuddySpace.jar

echo "Deploying US gateway (BillBuddyGateway.jar, delegator+sink connected to EMEA)..."
already_deployed us-manager US-gateway || /opt/gigaspaces/bin/gs.sh --server=us-manager service deploy \
  --zones=US-gateway \
  -p localGatewayName=US \
  -p remoteGatewayName=EMEA \
  -p localSpaceUrl=jini://*/*/wanSpaceUS \
  -p requiresBootstrap=false \
  -p localLookupHost=us-gateway-gsc \
  -p localLookupPort=4174 \
  -p localCommunicationPort=8201 \
  -p remoteLookupHost=emea-gateway-gsc \
  -p remoteLookupPort=4174 \
  -p remoteCommunicationPort=8201 \
  US-gateway /deploy/BillBuddyGateway.jar

echo "US deployment complete. The gateway is connected to EMEA, but wanSpaceUS"
echo "has no active outbound gateway target yet -- see README.md to add one."
