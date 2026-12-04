# gs-persist-training - development environment

Persistence Training labs, formerly the `xap-persist-training` repository. For the list of labs see the
[main README](../README.md#persistence-training-labs).

## Prerequisites

Before you start please verify that you have on your machine the following:

1. `JDK` - Oracle JDK or OpenJDK, preferably version 25. GigaSpaces 18.0.1 requires Java 25.
1. `Maven`
1. `Intellij` - this is the preferred Java IDE, although other IDEs will work.
1. `Docker` - labs 03-07 run PostgreSQL, MongoDB and Kafka in Docker containers.
1. `Git`

## Getting the labs

The labs are part of the `gs-core-dev-training` repository. See [Getting the labs](../README.md#getting-the-labs) in the
main README.

From here forward please follow the trainer instructions. The course is based on hands-on labs, which you need to
perform one by one, in order. Labs 03-06 have an exercise project, where you complete the missing code, and a
solution project.

## Downloading GigaSpaces jars

Some corporate networks do not allow connecting directly to external Maven repositories. In this case, run:

`$GS_HOME/bin/gs maven install`

This will copy the GigaSpaces jars (bundled with your installation) to your local .m2 Maven repository. Third-party
dependencies (Hibernate, the PostgreSQL and MongoDB drivers, Kafka clients) are still downloaded from Maven Central.

## runConfigurations

Many labs will have an instruction to copy the runConfigurations directory to the .idea folder to enable the Java
Application configurations. See [runConfigurations](../gs-core-dev-training/README.md#runconfigurations) in the
gs-core-dev-training README.

## Docker data directories

The Docker Compose files in labs 03-06 keep the database files in a `postgres_data` or `mongo_data` folder next to
`docker-compose.yaml`. These folders are ignored by git and are not removed by `docker compose down -v`. On Linux they
are owned by the container user, so deleting them may need `sudo`.
