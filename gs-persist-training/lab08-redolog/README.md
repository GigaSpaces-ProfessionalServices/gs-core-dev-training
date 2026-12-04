# gs-persist-training - lab08-redolog

## Lab Goals

 * Configure Redolog, explore Redolog content when configured with SQLite, flush memory portion to disk, replay redolog.

## Lab Description

 * During this lab you will deploy a space that's configured for a mirror, without actually deploying one, to generate a redolog. We will run Writer to write data into the space.
 * We will use a distributed task to flush the redolog data onto the disk.
 * We will use a ProcessRedoLog to read data from SQLite and replay it.
 * We will use a SQLite Browser to view redolog Data.
 * This example uses a space with one partition. For multiple partitions you should run ProcessRedoLog per each redolog file on all machines.
 * The flush step will be done automatically in undeploy or shutdown, starting from version 16.4:
     * When setting `com.gs.redolog.flush.on.shutdown` to true, the redolog file will be copied to `$GS_HOME/work/redolog-backup`.
     * You can get notification about it by implementing `com.gigaspaces.utils.RedologFlushNotifier` and setting `com.gs.redolog.flush.notify.class` with the related class name, and placing the jar containing it under `$GS_HOME/lib/platform/ext`.
     * You should also increase the shutdown hook timeout to allow time for the above process, by setting `com.gs.shutdownhook.timeout` (unit is seconds).

## Generate a Redolog

1. Start a grid with 2 GSC `./gs.sh host run-agent --auto --gsc=2`

   Note: stop the previous lab's grid first (`./gs.sh host kill-agent`). If a mirror PU from an earlier lab (lab03's
   or lab07's, both named `mirror-service`) is still deployed, the redolog space connects to it and the mirror rejects
   the channel with `UnknownReplicationSourceException`. The redolog is still retained, but the replication statistics
   are noisier.
2. Have a look at CustomSpaceConfig in my-app-space module. Verify the configuration is clear
3. Deploy my-app-space (1 partition with ha) `./gs.sh pu deploy --partitions=1 --ha my-app-space-pu $PROJ_DIR/my-app-space/target/my-app-space-1.0-SNAPSHOT.jar`

   The PU is named `my-app-space-pu`, but the space it creates is named `redolog` (see `gs-service-config.yaml`).
   The `gs.sh space ...` commands below take the space name.
4. Have a look at Writer in the redolog-client module.
5. Run Writer
6. Check the space data and the redolog size.
   * Space data: in SpaceDeck (http://localhost:9090) open Spaces -> `redolog` -> Space Types, or run
     `./gs.sh space info --type-stats redolog`. Expect 2 `Person` and 6 `Product` objects (the counts can take a few
     seconds to refresh). To see the objects themselves, use SpaceDeck Data Query or
     `./gs.sh space query redolog com.mycompany.app.model.Product`.
   * Redolog size: the redolog is the backlog kept for the mirror that was never deployed. Run
     `./gs.sh space info-instance --replication-stats redolog~1_1` and look at the `mirror-service` channel:
     `Redo Log Retained Size` is the number of packets kept (15 after Writer). You can also see this in SpaceDeck under
     Spaces -> `redolog` -> Instances -> Instance ID -> Replication Statistics.

## Flush the Redolog to Disk

1. Have a look at FlushRedoLogToDisk in redolog-client module. Verify you understand the flow.
2. Run FlushRedoLogToDisk. It prints `totalFlushedPackets = 15`.
3. Install SQLite browser https://sqlitebrowser.org/dl/
4. Open SQLite browser with file: `$GS_HOME/work/redo-log/redolog/sqlite_storage_redo_log_redolog_container1` (redolog is name of the space)

   Or use the sqlite3 CLI:
   `sqlite3 $GS_HOME/work/redo-log/redolog/sqlite_storage_redo_log_redolog_container1 "select redo_key, type_name, operation_type, uuid from REDO_LOGS"`

   ![sqlite screenshot](./Pictures/sqlite.png)

   Note: the contents of the SQLite database are in serialized format that the redo log understands and are not the actual objects.
5. Copy files under `$GS_HOME/work/redo-log/redolog` to a backup location, e.g. `$HOME/backup/work/redo-log/redolog`:

   ```bash
   mkdir -p $HOME/backup/work/redo-log
   cp -r $GS_HOME/work/redo-log/redolog $HOME/backup/work/redo-log/
   ```

   Copy the whole folder: right after the flush the data may still be in the `-wal` file, and ProcessRedoLog also needs
   `redolog_container1_code_map`.

## Replay the Redolog

1. Shutdown the grid: `./gs.sh host kill-agent`
2. Start the grid again: `./gs.sh host run-agent --auto --gsc=2`
3. Deploy my-app-space (1 partition with ha). See all is empty as expected.
   (Until the types are introduced again, `./gs.sh space query redolog com.mycompany.app.model.Product` fails with
   "Query validation failed".)
4. Run ProcessRedoLog to write all data back to space, pointing it to `$GS_HOME`, which is the backup location, by setting the VM arg, e.g. `-Dcom.gs.home="$HOME/backup"`, and the relevant space and container names as program arguments, e.g. `redolog redolog_container1`

   It prints each replayed operation (writes, the transaction blocks, the change and the removes). A warning about a
   missing `config/security/security.properties` under the backup home is harmless.
5. Compare space data with original data: 2 `Person` and 6 `Product` objects, with `Train` at price 13 (written as 11,
   then incremented by 2) and `coffee-machine-2` at price 77.
