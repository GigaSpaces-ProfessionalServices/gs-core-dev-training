# gs-core-dev-training

This repository contains the labs for GigaSpaces training:

- [`gs-core-dev-training`](gs-core-dev-training) - Core Developer Training. See [gs-core-dev-training/README.md](gs-core-dev-training/README.md) for prerequisites and development IDE (Maven / IntelliJ) setup.
- [`gs-admin-training`](gs-admin-training) - Admin Training. For more information see the [course syllabus](https://docs.google.com/spreadsheets/d/10Svq6s90eDw-Ger8TJogyVWLy0FcdfSF3EgtilCd2XY/edit#gid=0).
- [`gs-persist-training`](gs-persist-training) - Persistence Training (formerly the `xap-persist-training` repository). See [gs-persist-training/README.md](gs-persist-training/README.md) for prerequisites (including Docker) and setup.
- [`gs-wan-training`](gs-wan-training) - WAN Gateway Training. See [gs-wan-training/README.md](gs-wan-training/README.md) for prerequisites (Docker) and how the labs run.

## Getting the labs

Go to the location where you want lab content to be stored and run:

```bash
git clone https://github.com/GigaSpaces-ProfessionalServices/gs-core-dev-training.git
```

Or download the zip from this repository and extract it, preferably to your home directory.

## Core Developer Training labs

| Lab | Topic | Features | Directories |
|-----|-------|----------|-------------|
| - | Core GigaSpaces API (Jupyter notebooks) | `GigaSpace` write/read/take, `SQLQuery`/`IdQuery`, `SpaceDocument`, Change API (`ChangeSet`), colocated `Task` execution, aggregations | [gs-dev-jupyter-lab](gs-core-dev-training/gs-dev-jupyter-lab) |
| 11 | Space-Based Remoting | `@RemotingService`, executor remoting (broadcast and `@Routing`-routed), remote result reducers, BillBuddy sample app | [lab11-space_based_remoting-exercise](gs-core-dev-training/lab11-space_based_remoting-exercise)<br>[lab11-space_based_remoting-solution](gs-core-dev-training/lab11-space_based_remoting-solution) |
| 12 | Event Processing | Event containers: `@Polling` and `@Notify`, event templates, monitoring events | [lab12-event_processing-exercise](gs-core-dev-training/lab12-event_processing-exercise)<br>[lab12-event_processing-solution](gs-core-dev-training/lab12-event_processing-solution) |
| 13 | Transactions | Transactional event processing, Spring `@Transactional` with the Distributed Transaction Manager, `ChangeSet`, monitoring transactions via REST Manager API | [lab13-transactions-exercise](gs-core-dev-training/lab13-transactions-exercise)<br>[lab13-transactions-solution](gs-core-dev-training/lab13-transactions-solution) |
| 14 | Persistency | Mirror Service, asynchronous persistence (write-behind) to PostgreSQL via Hibernate | [lab14-persistency-exercise](gs-core-dev-training/lab14-persistency-exercise)<br>[lab14-persistency-solution](gs-core-dev-training/lab14-persistency-solution) |
| 15 | Durable Task | `DurableTask` (extends `DistributedTask`), task survives failover, `@SupportCodeChange` | [lab15-durable_task-example](gs-core-dev-training/lab15-durable_task-example) |
| 16 | JDBC v3 | GigaSpaces JDBC driver: SQL queries, joins, aggregates, dynamic DDL/DML | [lab16-jdbc_v3-example](gs-core-dev-training/lab16-jdbc_v3-example) |
| 17 | Custom Aggregator | Custom `SpaceEntriesAggregator`, `AggregationSet`, compared with an equivalent plain SQL query | [lab17-custom_aggregator-example](gs-core-dev-training/lab17-custom_aggregator-example) |
| 18 | Dynamic Filter | JDBC `DYNAMIC_FILTER` hint, `@SpaceRouting` alignment and colocated joins | [lab18-dynamic_filter-example](gs-core-dev-training/lab18-dynamic_filter-example) |
| 19 | Distributed Tracing | OpenTelemetry-based tracing of space operations, Zipkin as the backend | [lab19-distributed_tracing-example](gs-core-dev-training/lab19-distributed_tracing-example) |
| 20 | Billing App | `gs.sh blueprint generate`, multi-module project: `@RemotingService`, `@Polling` containers, REST service, deploy locally or to Kubernetes (Helm) | [lab20-billing_app-example](gs-core-dev-training/lab20-billing_app-example) |
| 21 | Property Storage Adapter | Custom `PropertyStorageAdapter` with `@SpacePropertyStorageAdapter` to transparently compress an XML property | [lab21-storage_adapter-example](gs-core-dev-training/lab21-storage_adapter-example) |
| 22 | Off-heap Blobstore | Off-heap blobstore read in place: predicate pushdown, built-in and custom aggregators, space iterators, read-modify-write | [lab22-offheap_blobstore-example](gs-core-dev-training/lab22-offheap_blobstore-example) |
| 23 | gRPC SpaceService | Interact with the space in any language through REST v3: generated clients, value mapping, change vs read-modify-write, caveats, native vs gRPC cost | [lab23-grpc-example](gs-core-dev-training/lab23-grpc-example) |

## Admin Training labs

| Lab | Topic | Features | Directories |
|-----|-------|----------|-------------|
| 01 | GigaSpaces setup and installation | Introduction, start the service grid, one-click install script | [lab01-gs_setup/01-introduction](gs-admin-training/lab01-gs_setup/01-introduction)<br>[lab01-gs_setup/02-one_click_deploy](gs-admin-training/lab01-gs_setup/02-one_click_deploy) |
| 03 | Application Components | Deploy/test/undeploy a space via CLI, REST v3, SpaceDeck, GS-UI; self-healing | [lab03-application_components](gs-admin-training/lab03-application_components) |
| 04 | The Bill Buddy Application | Deploy the BillBuddy space, feeders, distributed executor and web app | [lab04-BillBuddy_training_example](gs-admin-training/lab04-BillBuddy_training_example) |
| 05 | GigaSpaces SpaceDeck | SpaceDeck tour with the ui-demo tool: alerts (CPU, memory, unavailability, no backups), create/remove containers, scale a service | [lab05-spacedeck](gs-admin-training/lab05-spacedeck) |
| 06 | GigaSpaces Metrics | InfluxDB, Grafana dashboards (Docker) | [lab06-metrics](gs-admin-training/lab06-metrics) |
| 07 | GigaSpaces Manager | Multi-manager cluster (Docker Compose; older Vagrant version kept), ZooKeeper client example | [lab07-gigaspaces_manager](gs-admin-training/lab07-gigaspaces_manager) |
| 08 | Hot Deploy Procedure | Update PU code with the custom REST upgrade plugin | [lab08-hot_deploy](gs-admin-training/lab08-hot_deploy) |
| 09 | Zone-Based Deployment with the CLI | Zoned GSCs, `pu deploy --zones`, verify via `gs.sh` and REST v3 | [lab09-zone_deployment](gs-admin-training/lab09-zone_deployment) |
| 10 | GigaSpaces REST Manager API | Why REST v3, SpaceDeck on the same API, curl + jq: create GSCs, deploy, load data, relocate, alerts, then automate the build with one script | [lab10-rest_manager_api](gs-admin-training/lab10-rest_manager_api) |
| 11 | Grid Security | Secured grid, password encryption, roles, secured space | [lab11-security](gs-admin-training/lab11-security) |
| 12 | MemoryXtend | BillBuddy with RocksDB blobstore, restore from disk | [lab12-memoryxtend](gs-admin-training/lab12-memoryxtend) |
| 13 | Kubernetes | minikube, Helm charts, operator, vertical scaling | [lab13-kubernetes](gs-admin-training/lab13-kubernetes) |
| 14 | Storage Optimization | Compare storage types with heap dumps (Eclipse MAT) | [lab14-storage_optimization](gs-admin-training/lab14-storage_optimization) |
| 15 | GigaSpaces ODSX | Setup, tiered storage, data engine | [lab15-odsx](gs-admin-training/lab15-odsx) |

## Persistence Training labs

| Lab | Topic | Features | Directories |
|-----|-------|----------|-------------|
| 01 | GigaSpaces setup and installation | Install GigaSpaces and IntelliJ, set `JAVA_HOME` and lookup groups, start the service grid, online documentation and support resources | [lab01-introduction](gs-persist-training/lab01-introduction) |
| 02 | The BillBuddy Application | Deploy the BillBuddy space, account and payment feeders and web app: the deployment process used in the later labs | [lab02-BillBuddy_training_example](gs-persist-training/lab02-BillBuddy_training_example) |
| 03 | Persistency - The Mirror Service | Mirror Service, asynchronous persistence (write-behind) to PostgreSQL (Docker) via Hibernate, `SpaceSynchronizationEndpointExceptionHandler`, replication statistics | [lab03-mirror-exercise](gs-persist-training/lab03-mirror-exercise)<br>[lab03-mirror-solution](gs-persist-training/lab03-mirror-solution) |
| 04 | Initial Load - Space Classes | Hibernate `SpaceDataSource`: initial load of the full dataset from PostgreSQL, custom initial load with `@SpaceInitialLoadQuery` | [lab04-initial_load-exercise](gs-persist-training/lab04-initial_load-exercise)<br>[lab04-initial_load-solution](gs-persist-training/lab04-initial_load-solution) |
| 05 | NoSQL Space Document Persistency | `SpaceDocument` persistence to MongoDB (Docker) with the MongoDB sync endpoint and data source, initial load of the persisted documents | [lab05-nosql_spacedocument_persistence-exercise](gs-persist-training/lab05-nosql_spacedocument_persistence-exercise)<br>[lab05-nosql_spacedocument_persistence-solution](gs-persist-training/lab05-nosql_spacedocument_persistence-solution) |
| 06 | Custom Persistency | Custom `SpaceSynchronizationEndpoint` and `ManagedEntriesSpaceDataSource` with plain JDBC DAOs (no Hibernate), PostgreSQL (Docker), initial load | [lab06-custom_persistence-exercise](gs-persist-training/lab06-custom_persistence-exercise)<br>[lab06-custom_persistence-solution](gs-persist-training/lab06-custom_persistence-solution) |
| 07 | Schema Evolution | Run v1 and v2 services side by side: `SpaceTypeSchemaAdapter`, Kafka (Docker) as a buffer before MongoDB, temporary and final mirrors, load v1 data into v2 | [lab07-schema_evolution](gs-persist-training/lab07-schema_evolution) |
| 08 | Redolog explored using SQLite | SQLite-backed redo log of a space whose mirror is never deployed, flush the redo log to disk with a `DistributedTask`, inspect it in SQLite, replay it into an empty space | [lab08-redolog](gs-persist-training/lab08-redolog) |

## WAN Training labs

| Lab | Topic | Features | Directories |
|-----|-------|----------|-------------|
| 01 | Active-Passive Replication | One-directional WAN replication from US to EMEA (delegator only on US, sink only on EMEA), two grids in Docker, SpaceDeck Compare view | [lab01-active_passive](gs-wan-training/lab01-active_passive) |
| 02 | Active-Active Replication | Bidirectional WAN replication, one space module and one gateway module deployed per site with `-p` overrides | [lab02-active_active](gs-wan-training/lab02-active_active) |
| 03 | WAN Bootstrap | `requires-bootstrap` blocks replication to a new site until the Admin API (`bootstrapFromGatewayAndWait`) copies the existing data over | [lab03-wan_bootstrap-exercise](gs-wan-training/lab03-wan_bootstrap-exercise)<br>[lab03-wan_bootstrap-solution](gs-wan-training/lab03-wan_bootstrap-solution) |
| 04 | Replication Filter | `IReplicationFilter` on the US space: only Europe users replicate to EMEA, other types replicate in full | [lab04-wan_gateway_filter-exercise](gs-wan-training/lab04-wan_gateway_filter-exercise)<br>[lab04-wan_gateway_filter-solution](gs-wan-training/lab04-wan_gateway_filter-solution) |
| 05 | Conflict Resolution | Custom `ConflictResolver` on the gateway sink: conflicts from EMEA are aborted, conflicts from US override | [lab05-wan_gateway_conflict-exercise](gs-wan-training/lab05-wan_gateway_conflict-exercise)<br>[lab05-wan_gateway_conflict-solution](gs-wan-training/lab05-wan_gateway_conflict-solution) |
| 06 | Modify Gateway Targets | Add and remove a gateway target at runtime with the Admin API, gateway beans in Spring `@Configuration` classes | [lab06-wan_gateway_modify_target](gs-wan-training/lab06-wan_gateway_modify_target) |
| 10 | Active-Active on Real Nodes | Active-active topology on two real hosts (e.g. AWS EC2) without Docker, both nodes' scripts generated from one `values.yaml` with `gs.sh blueprint generate`, `SpaceDocument` | [lab10-active_active_on_nodes](gs-wan-training/lab10-active_active_on_nodes) |
