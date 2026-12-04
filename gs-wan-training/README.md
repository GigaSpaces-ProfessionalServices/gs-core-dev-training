# gs-wan-training - lab environment

WAN Gateway Training labs. For the list of labs see the
[main README](../README.md#wan-training-labs).

The labs cover GigaSpaces' WAN Gateway: one-directional and bidirectional replication between two sites (US and
EMEA), bootstrapping a new site, replication filters, conflict resolution, and adding/removing gateway targets at
runtime. Labs 01-06 run both sites' grids as Docker containers on one machine. Lab 10 deploys to two real hosts
instead.

## Prerequisites

Before you start please verify that you have on your machine the following:

1. `JDK` - Oracle JDK or OpenJDK, version 25. The labs are built on the host, and GigaSpaces 18.0.1 requires Java 25.
1. `Maven`
1. `Docker` and Docker Compose v2 - labs 01-06 run the grids, feeders and admin clients in containers.
1. The `gigaspaces/smart-cache-enterprise:18.0.1` image (about 2.4 GB). `docker compose up` pulls it on first use,
   or pull it ahead of time with `docker pull gigaspaces/smart-cache-enterprise:18.0.1`.
1. `Git`

A local GigaSpaces installation is not needed for labs 01-06. Lab 10 needs the GigaSpaces 18.0.1 distribution on each
host and two machines (for example AWS EC2 instances); see its README.

## Getting the labs

The labs are part of the `gs-core-dev-training` repository. See [Getting the labs](../README.md#getting-the-labs) in the
main README.

From here forward please follow the trainer instructions. Labs 03-05 have an exercise project, where you complete
the code marked `TODO`, and a solution project. Each exercise has the same modules and Docker Compose setup as its
solution.

## Maven dependencies

Each lab is a standalone Maven reactor. The GigaSpaces artifacts are downloaded from the GigaSpaces Maven repository
(`https://maven-repository.openspaces.org`), which each lab's `pom.xml` declares. Third-party dependencies come from
Maven Central.

## Running a lab

Every Docker-based lab follows the same pattern; the lab's README gives the exact steps and the checks to run:

```bash
# 1. Build the lab's reactor on the host
mvn install

# 2. Start both sites' grids and deploy the space and gateway processing units
cd docker
docker compose up -d
docker compose logs -f us-deployer emea-deployer   # wait for "deployment complete."

# 3. Feed data into a site
docker compose --profile feeder run --rm us-feeder
```

- The containers mount the jars from each module's `target/` directory, so run `mvn install` before
  `docker compose up`.
- The US manager publishes SpaceDeck and the REST V3 API on http://localhost:19090, the EMEA manager on
  http://localhost:29090. All the labs use these ports, so run one lab at a time and tear it down
  (`docker compose down -v`, with the lab's profiles where its README says so) before starting the next.
- The lab READMEs check results with `gs.sh` from a throwaway container on the lab's Docker network, for example:

  ```bash
  docker run --rm --network docker_wan-net --entrypoint /bin/bash \
    gigaspaces/smart-cache-enterprise:18.0.1 -c \
    "/opt/gigaspaces/bin/gs.sh --server=emea-manager space info --type-stats wanSpaceEMEA"
  ```

Each lab's `docker/build-notes.md` explains the design of its Docker setup. You don't need it to run the lab.
