#!/usr/bin/env bash

# Run from either node (or anywhere that can reach the target site's manager) to
# write WanEvent documents into one site's space via wan-feeder.jar, then watch
# them replicate to the other side with verify.sh.
#
#   ./feed.sh siteA [count]
#   ./feed.sh siteB [count]
#
# If this can't find the space (FinderException/CannotFindSpaceException), check
# whether -Dcom.gs.smart-externalizable.enabled is set the same way on the grid
# (GS_OPTIONS_EXT in settings.sh) and on the feeder's java command line at the
# end of this script (it does not read GS_OPTIONS_EXT). It is a supported
# GigaSpaces setting, but the server and its clients must agree on it: setting it
# on the grid only (as the example this lab was originally built from did)
# leaves the client unable to get a working proxy to a space it can see.
# See build-notes.md, "Known gotcha".

SCRIPTS_DIR="`dirname \"$0\"`"
SCRIPTS_DIR="`( cd \"$SCRIPTS_DIR\" && pwd )`"

source $SCRIPTS_DIR/settings.sh

if [ "$1" == "siteA" ]; then
  HOST="$SITE_A_HOST"
  SITE_NAME="$SITE_A_NAME"
  SPACE_NAME="$SITE_A_SPACE_NAME"
elif [ "$1" == "siteB" ]; then
  HOST="$SITE_B_HOST"
  SITE_NAME="$SITE_B_NAME"
  SPACE_NAME="$SITE_B_SPACE_NAME"
else
  echo "Usage: $0 siteA|siteB [count]"
  exit 1
fi

COUNT="${2:-100}"

PROJECT_DIR="`( cd \"$SCRIPTS_DIR/..\" && pwd )`"
FEEDER_JAR="$PROJECT_DIR/lib/wan-feeder.jar"

$JAVA_HOME/bin/java \
  -Dcom.gs.jini_lus.locators=$HOST:$SPACE_MANAGER_LOOKUP_PORT \
  -jar $FEEDER_JAR $SPACE_NAME $SITE_NAME $COUNT
