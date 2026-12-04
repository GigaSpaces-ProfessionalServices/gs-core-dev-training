# Runs the already-built uber jar (target/ModifyGatewayTarget-jar-with-dependencies.jar).
# Build the jar on the host first: mvn -pl ModifyGatewayTarget -am install
# Then: docker compose build modify-target
FROM eclipse-temurin:25-jre

WORKDIR /app
COPY target/ModifyGatewayTarget-jar-with-dependencies.jar app.jar

# GigaSpaces 18.x: when the Admin API discovers a manager it reads the
# ZooKeeper client port from $GS_HOME/config/zookeeper/zoo.cfg. A standalone
# client has no GigaSpaces home, so without this file discovery of the lookup
# service and GSM fails silently (logged only through log4j, which has no
# appender here) and admin.getGateways().waitFor(...) blocks forever.
RUN mkdir -p /app/gs/config/zookeeper && echo "clientPort=2181" > /app/gs/config/zookeeper/zoo.cfg

# LOCATORS:     the site's own manager, e.g. "us-manager"
# SPACE_NAME:   the space whose target list to change, e.g. "wanSpaceUS"
# GATEWAY_NAME: the target gateway name to add or remove, e.g. "EMEA"
# ACTION:       "add" or "remove"
# All read via System.getenv, no shell interpolation needed since none is
# baked into the command line.
ENTRYPOINT ["java", "-Dcom.gs.home=/app/gs", "-jar", "app.jar"]
