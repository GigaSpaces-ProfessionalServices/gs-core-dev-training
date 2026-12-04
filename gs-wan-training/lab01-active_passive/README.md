# lab01-active_passive

Active-passive WAN replication can be one of the strategies to deal with disaster recovery: a live site keeps a geographically remote standby continuously in sync, so there's always a safe copy ready if the primary site fails.

This lab covers the WAN Gateway active-passive topology: two sites, US and EMEA, connected by one-directional replication. The whole grid runs as Docker containers. This is a solution lab, so everything described below is already implemented and working.

## Lab Goals

- Get familiar with the WAN Gateway active-passive topology.
- Deploy the topology in Docker, feed data into the active site, and confirm it replicates to the passive site.

## Lab Description

US is the active site: writes land there and replicate out to EMEA. EMEA is the passive site: it only ever receives replicated data and never delegates anything back. Replication is strictly one-directional, US to EMEA.

![US replicating to EMEA over WAN](Pictures/Picture1.png)

## Prerequisites

- Docker and Docker Compose v2
- The `gigaspaces/smart-cache-enterprise:18.0.1` image
- Maven, to build the reactor's modules

## Topology

Six containers total, three per site: a manager, a space-GSC container running all four space GSCs (2 partitions x 1 backup), and a dedicated gateway-GSC.

```
 wan-net (172.28.0.0/16), one flat network
 ┌──────────────────────────────┐           ┌───────────────────────────────┐
 │ us-manager    172.28.1.10    │           │ emea-manager   172.28.2.10    │
 │ us-space-gsc  172.28.1.21    │           │ emea-space-gsc 172.28.2.21    │
 │ us-gateway-gsc 172.28.1.30  ──delegator──▶ 172.28.2.30  emea-gateway-gsc │
 │   (delegator only, no sink)  │           │   (sink only, no delegator)   │
 └──────────────────────────────┘           └───────────────────────────────┘
```

US's gateway only has a delegator; EMEA's only has a sink. Because the two sides are structurally asymmetric this way, the space and gateway roles are each their own dedicated module per site rather than one shared module deployed twice. See the Notes section below for the implementation rationale.

## Module structure

- `BillBuddyModel` - shared domain classes (`User`, `Merchant`, `Payment`) used by every other module.
- `BillBuddyAccountFeeder` - a standalone client that writes users, merchants, and payments into a space.
- `BillBuddySpaceUS` - the active space; has `gateway-targets` and delegates to EMEA.
- `BillBuddySpaceEMEA` - the passive space; a plain space with no `gateway-targets`, receive-only.
- `BillBuddyGatewayUS` - the WAN gateway delegator for US.
- `BillBuddyGatewayEMEA` - the WAN gateway sink for EMEA.

All six live in this lab's own standalone Maven reactor. `BillBuddyModel` and `BillBuddyAccountFeeder` are duplicated here rather than shared with `lab02-active_active`, matching how each lab in this training set is independently self-contained.

## Build and run it

```bash
# 1. Build the reactor
mvn install

# 2. Bring up both sites' grids and deploy the space/gateway PUs
cd docker
docker compose up -d
docker compose logs -f us-deployer emea-deployer

# 3. Feed data into US and watch it replicate to EMEA
docker compose --profile feeder run --rm us-feeder
```

## Verify replication

```bash
docker run --rm --network docker_wan-net --entrypoint /bin/bash \
  gigaspaces/smart-cache-enterprise:18.0.1 -c \
  "/opt/gigaspaces/bin/gs.sh --server=emea-manager space query wanSpaceEMEA \
   com.gigaspaces.training.billbuddy.model.Payment --max-results=2000 --columns=paymentId"
```

EMEA should show the same records US was fed: the query ends with `Results:    499`, the number of Payments the feeder wrote to US. There is no reverse-direction feeder: EMEA has no delegator, so nothing ever replicates back to US.

### Visual verification: SpaceDeck's Compare view

Both managers also serve SpaceDeck, the GigaSpaces web UI, at their root URL (it is served by the REST V3 service, `--restv3` in `docker-compose.yaml`). It is a friendlier alternative to the CLI query above for the same check:

1. Open http://localhost:19090/ (the US manager) in a browser and go to Management > Spaces. Each site is its own grid, so the US manager lists only `wanSpaceUS`.

   ![SpaceDeck Spaces view on the US manager listing wanSpaceUS, Healthy, 4/4 partitions](Pictures/Picture10.png)

2. Click `wanSpaceUS` to open its Space Types view: 16 Merchant, 499 Payment, and 20 User objects.

   ![wanSpaceUS Space Types view listing Merchant 16, Payment 499, and User 20](Pictures/Picture11.png)

3. Open the Compare tab, switch the Destination Space to Remote, and fill in the EMEA side: Space Name `wanSpaceEMEA`, Locator `emea-manager:4174`. Leave Lookup Group blank. Click Compare.

   ![Compare tab showing wanSpaceUS vs wanSpaceEMEA with a "Spaces match" banner and matching Merchant/Payment/User counts](Pictures/Picture12.png)

The banner should read "Spaces match — selected types are identical", with the same Merchant/Payment/User counts on both sides.

- US manager REST V3 API / Swagger UI: http://localhost:19090/api/v3/swagger-ui/index.html
- EMEA manager REST V3 API / Swagger UI: http://localhost:29090/api/v3/swagger-ui/index.html

These ports collide with `lab02-active_active`'s if both stacks run at the same time; bring up only one topology at a time, or remap ports in one of the two `docker-compose.yaml` files.

## Tear down

```bash
docker compose down -v
```

## Notes

See [docker/build-notes.md](docker/build-notes.md) for the implementation rationale behind this lab's Docker setup: why the network is flat rather than segmented, why the space and gateway roles are separate Maven modules instead of one shared module per role, and how each one gets packaged for Docker.
