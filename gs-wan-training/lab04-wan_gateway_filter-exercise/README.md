# lab04-wan_gateway_filter-exercise - WAN Gateway Filter

Not every record belongs on every continent. Data residency rules, or simply the cost of shipping data that a remote site will never use, often mean only a subset of what's written at one site should replicate to another. WAN Gateway replication filters let a site decide that on a per-object basis, instead of replicating everything indiscriminately.

## Lab Goals

- Get familiar with WAN Gateway replication filters.
- Deploy the active-active topology in Docker, feed US with a mix of users from every continent, and confirm only the Europe subset replicates to EMEA.

## This is an exercise lab

Two pieces are deliberately left for you to complete -- everything else here (module structure, Docker setup, deploy order) is already working:

- `ReplicationFilter/src/main/java/.../ReplicationFilter.java` -- the `process()` method is empty. Search for `TODO` in this file: it should discard any `User` write bound for `gateway:EMEA` unless the user's `location` is `Continent.Europe`.
- `BillBuddySpaceUS/src/main/resources/META-INF/spring/pu.xml` -- the filter bean's `class` and the `output-filter`'s `ref` are both left as the placeholder value `TODO`. Search for `TODO` in this file and wire them to the real filter bean.

Until both are filled in, US's space PU won't deploy (Spring can't resolve a class literally named `TODO`), so you'll want to fix these before step 2 below -- the rest of the lab (build, deploy, feed) is there to follow once they're wired up.

## Lab Description

`ReplicationFilter` is attached to US's space and inspects every `User` object about to replicate to EMEA. It should discard the write unless the user's `location` is `Continent.Europe`; every other object type, and everything replicating in the EMEA to US direction, is unaffected. Both sites otherwise run a full delegator and sink, so this is bidirectional active-active replication with one direction selectively filtered.

## Prerequisites

- Docker and Docker Compose v2
- The `gigaspaces/smart-cache-enterprise:18.0.1` image
- Maven, to build the reactor's modules

## Topology

Six containers total, three per site: a manager, a space-GSC container running all four space GSCs (2 partitions x 1 backup), and a dedicated gateway-GSC.

```
 wan-net (172.28.0.0/16), one flat network
 ┌───────────────────────────────┐    ┌─────────────────────────────────┐
 │ us-manager    172.28.1.10     │    │ emea-manager   172.28.2.10      │
 │ us-space-gsc  172.28.1.21     │    │ emea-space-gsc 172.28.2.21      │
 │  (filter attached)            │    │  (no filter)                    │
 │ us-gateway-gsc  172.28.1.30 ──┼────┼── 172.28.2.30  emea-gateway-gsc │
 └───────────────────────────────┘    └─────────────────────────────────┘
```

The gateway PU has no asymmetry between sites, so it's one shared `BillBuddyGateway` module deployed twice. The space PU does: US carries the filter bean, EMEA doesn't, which is a structural difference (an entire extra bean and element present only on one side, not just a different value), so the space PU is two separate modules rather than one shared one. See the Notes section below for the implementation rationale.

## Module structure

- `BillBuddyModel` - shared domain classes (`User`, `Merchant`, `Payment`) used by every other module.
- `BillBuddyAccountFeeder` - a standalone client that writes users, merchants, and payments into a space.
- `ReplicationFilter` - the filter implementation, attached only to US's space. `process()` should discard any `User` write bound for EMEA unless `location == Continent.Europe` -- this is one of the two TODOs above.


- `BillBuddySpaceUS` - the space module carrying the filter, wired in via `<os-core:space-replication-filter>` -- the other TODO above.


- `BillBuddySpaceEMEA` - the space module with no filter.
- `BillBuddyGateway` - the WAN gateway module (delegator and sink), deployed once per site with `-p` overrides.

All six live in this lab's own standalone Maven reactor. `BillBuddyModel` and `BillBuddyAccountFeeder` are duplicated here rather than shared with the other labs in this training set, matching how each one is independently self-contained.

## Build and run it

```bash
# 1. Build the reactor
mvn install

# 2. Bring up both sites' grids and deploy the space/gateway PUs
cd docker
docker compose up -d
docker compose logs -f us-deployer emea-deployer
```

Wait until both deployers print "deployment complete" (`US deployment complete.` and `EMEA deployment complete.`).

```bash
# 3. Feed US with a random mix of continents
docker compose --profile feeder run --rm us-feeder
```

## Verify the filter

Once both TODOs are filled in: EMEA should only have the Europe subset of the Users fed into US; every other object type replicates in full.

```bash
docker run --rm --network wan-gateway-filter_wan-net --entrypoint /bin/bash \
  gigaspaces/smart-cache-enterprise:18.0.1 -c \
  "/opt/gigaspaces/bin/gs.sh --server=emea-manager space query wanSpaceEMEA \
   com.gigaspaces.training.billbuddy.model.User --max-results=50 --columns=userAccountId --columns=location"
```

The feeder picks each User's continent at random, so the exact rows vary. In a verified run, 1 of US's 20 Users was in Europe, and that is the only User in EMEA:

```
userAccountId    location
16               Europe

SUMMARY
Results:    1
```

Compare all types with `space info --type-stats` on both sides: Payments (499) and Merchants (16) match, while Users differ (20 in US, only the Europe ones in EMEA).

```bash
docker run --rm --network wan-gateway-filter_wan-net --entrypoint /bin/bash \
  gigaspaces/smart-cache-enterprise:18.0.1 -c \
  "/opt/gigaspaces/bin/gs.sh --server=emea-manager space info --type-stats wanSpaceEMEA"
```

- US manager REST V3 API / Swagger UI: http://localhost:19090/api/v3/swagger-ui/index.html
- EMEA manager REST V3 API / Swagger UI: http://localhost:29090/api/v3/swagger-ui/index.html

## Tear down

```bash
docker compose down -v
```

## Notes

See [docker/build-notes.md](docker/build-notes.md) for the implementation rationale behind this lab's Docker setup: why `BillBuddySpaceUS`/`BillBuddySpaceEMEA` are two separate modules instead of one shared one, and how `ReplicationFilter` is built and bundled. This lab also reuses `lab02-active_active`'s grid-level design (flat network, `BillBuddyGateway` as a shared module deployed twice); see [lab02-active_active/docker/build-notes.md](../lab02-active_active/docker/build-notes.md) for that.
