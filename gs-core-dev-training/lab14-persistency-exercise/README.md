# gs-core-dev-training - lab14-persistency-exercise

## Persistency – Mirror Service

###### Lab Goals

1. Understand the tasks involved in implementing a mirror service.
2. Implement a mirror service.

###### Lab Description

This lab includes 1 exercise in which we will perform the tasks required to implement a mirror service.  
Use the slides from the lesson as a reference.  
The mirror service persists the space data to a PostgreSQL database that runs in Docker.
(If you prefer to install MySQL natively instead, see [MYSQL.md](MYSQL.md).)

## 1 Lab setup

Make sure you restart the service grid (or at least undeploy all Processing Units)

```
$GS_HOME/bin/gs.sh host run-agent --auto --gsc=6
```
In another console window, check what's deployed and undeploy anything left over from a previous lab:
```
$GS_HOME/bin/gs.sh service list
$GS_HOME/bin/gs.sh service undeploy <name>
```

1. Open gs-core-dev-training/lab14-persistency-exercise project with Intellij (*open the pom.xml file*)
2. Run `mvn package`
```
    ~/gs-core-dev-training/lab14-persistency-exercise$ mvn package  
  
    [INFO] ------------------------------------------------------------------------  
    [INFO] Reactor Summary:  
    [INFO]  
    [INFO] lab14-exercise 1.0-SNAPSHOT ........................ SUCCESS [  0.994 s]  
    [INFO] BillBuddyModel ..................................... SUCCESS [  5.310 s]  
    [INFO] BillBuddy_Space .................................... SUCCESS [  1.187 s]  
    [INFO] BillBuddyAccountFeeder ............................. SUCCESS [  1.401 s]  
    [INFO] BillBuddyPaymentFeeder 1.0-SNAPSHOT ................ SUCCESS [  1.293 s]  
    [INFO] ------------------------------------------------------------------------  
    [INFO] BUILD SUCCESS  
```

3. Copy the runConfigurations directory to the .idea project directory.

    *This will add the predefined applications to your Intellij IDE. The runConfigurations will be used in a later step to run components from the IDE.*

    1. Restart Intellij

## 2 Persistency – Mirror Service Implementation

#### 2.1 Start the PostgreSQL DB (Docker) for this lesson.

1. Make sure Docker is installed and running (Docker Desktop on Windows/Mac, Docker Engine with the Compose plugin on Linux).
2. From the lab directory, start PostgreSQL:
```
    ~/gs-core-dev-training/lab14-persistency-exercise$ docker compose up -d
```
   This starts a `postgres:16` container named `billbuddy-postgres` on `localhost:5432` (see [docker-compose.yaml](docker-compose.yaml)).
   On first start it runs [init-postgresql.sql](init-postgresql.sql), which creates the `jbillbuddy` user (password `Giga1234$`)
   with privileges on the `jbillbuddy` database.
3. Validate that you can connect as the new user and that the database is empty:
```
    docker exec billbuddy-postgres psql -U jbillbuddy -d jbillbuddy -c '\dt'

    Did not find any relations.
```
   No tables exist yet. Hibernate creates them when the mirror service is deployed (`hibernate.hbm2ddl.auto=create`).
4. To stop the database at the end of the lab:
```
    docker compose down
```
   Add `-v` to also delete the database volume (all data). The init script runs again on the next start with an empty volume.

#### 2.2 Configure your space to be mirror service aware.

1. Modify your embedded Space pu.xml. `mirrored="true"` space element tag (Hint: Refer to BillBuddy_space pu.xml)

#### 2.3 Map the data model to tables (using Hibernate annotations.)

1. Search the data model to see which POJOs were chosen for persistency for our demo.
2. Examine specifically the User and Address relationship and try to figure out the meaning of the Hibernate annotations.

#### 2.4 Configure the mirror service.

The mirror service requires having to be configured appropriately.  
The lab is already configured correctly for you.  
Your task is to locate the file in which the configuration is defined.  
Basically you should be able to answer the following questions prior to configuring the environment.  

1. What space am I Mirroring?  
    Answer: BillBuddy-space
2. Which POJOs am I to persist?  
   Answer: In this lab we will persist: User, Merchant, Payment, ProcessingFee and Contract  
   Package Name: `com.gs.billbuddy.model`
3. What is the database (in most cases) that I am persisting to?  
   Answer: we will use PostgreSQL DB (in Docker) for demo purposes.
4. What are the DB user name, DB password, JDBC URL and JDBC Driver?  
   Answer (BillBuddyPersistency pu.xml):
```
    <bean id="dataSource" class="org.springframework.jdbc.datasource.DriverManagerDataSource">
        <property name="driverClassName" value="org.postgresql.Driver"/>
        <property name="url" value="jdbc:postgresql://localhost:5432/jbillbuddy"/>
        <property name="username" value="jbillbuddy"/>
        <property name="password" value="Giga1234$"/>
    </bean>
```

#### 2.5 The following tasks will make it clearer how to implement a Mirror service.

Hint: *Use slides from the lesson as a reference. Most tasks are already implemented.*

1. Expand BillBuddyPersistency and open the pu.xml file.
2. Locate the data source bean (DB Connection properties).
    Write down the user and the password for the PostgreSQL database  
    (You will use it later).
3. Specify Space Components to be mapped using package scanning.

Configure Spring to locate your Hibernate annotated classes.
1. Fill in the package to be scanned where your persistent POJOs are located.  
    (Search the POJOs in the model that were annotated with `@Entity` and write their full name in the SessionFactory bean).  
    `<property name="packagesToScan" value="com.gs.billbuddy.model" />`  
    Hint: *There are 5 classes only for this demo (but all in the same package)*
2. Specify the mirror to recognize the mirror space (*This step is already implemented*).
4. Complete the `os-core:mirror` and `os-core:source-space` namespace tags.  
    Use slides from the lesson as a reference.

Note: *`User` is a reserved word in PostgreSQL, so the SessionFactory sets `hibernate.globally_quoted_identifiers=true`.
Hibernate then quotes all table and column names, and you need to quote them in your SQL queries too (`"User"`, `"merchantAccountId"`).*

#### 2.6 Build the BillBuddyPersistency project.

Run `mvn package` again (see Lab setup). The BillBuddyPersistency jar is built with the BillBuddyModel jar and the Hibernate and JDBC driver jars included in its `lib/` folder.

#### 2.7 Deploy and test the Mirror service (and your space). <br />

1. Make sure the service grid (see Lab setup) and PostgreSQL (see 2.1) are running.
2. Deploy BillBuddy_Space to the service grid:
```
$GS_HOME/bin/gs.sh service deploy BillBuddy-space ~/gs-core-dev-training/lab14-persistency-exercise/BillBuddy_Space/target/BillBuddy_Space.jar
```
3. Deploy BillBuddyPersistency to the service grid:
```
$GS_HOME/bin/gs.sh service deploy BillBuddyPersistency ~/gs-core-dev-training/lab14-persistency-exercise/BillBuddyPersistency/target/BillBuddyPersistency.jar
```
4. Validate that the Mirror service is deployed. Open SpaceDeck at http://localhost:9090 and go to **Processing Units**. BillBuddyPersistency is listed with type mirror:

![snapshot](./Pictures/Picture2.png)

   Or from the command line, where it is listed with type MIRROR:
```
$GS_HOME/bin/gs.sh service list

NAME                    TYPE        SPACE              TOPOLOGY           STATUS    RESOURCE                    QUIESCED    INSTANCES COUNT
BillBuddy-space         STATEFUL    BillBuddy-space    partitioned 2,1    INTACT    BillBuddy_Space.jar         false       4
BillBuddyPersistency    MIRROR      mirror-service     -                  INTACT    BillBuddyPersistency.jar    false       1
```
5. Check the GSC log of the mirror service to validate that both primary space instances (one per partition) are connected to it.
   In SpaceDeck, click **BillBuddyPersistency**, open the **⋮** menu of the BillBuddyPersistency~1 instance and select **View Log**.
   Type `Channel established` in the search box and use the arrows to find the two `mirror-service` lines, one for BillBuddy-space1 and one for BillBuddy-space2:

![snapshot](./Pictures/Picture3.png)

   Or search the log files from the command line:
```
grep "mirror-service\] - Channel established" $GS_HOME/logs/*gsc*.log

... BillBuddyPersistency INFO [com.gigaspaces.replication.channel.in.BillBuddy-space1.primary-backup-reliable-async-mirror-1.mirror-service] - Channel established [source=...]
... BillBuddyPersistency INFO [com.gigaspaces.replication.channel.in.BillBuddy-space2.primary-backup-reliable-async-mirror-2.mirror-service] - Channel established [source=...]
```
6. Run BillBuddyAccountFeeder
7. Run BillBuddyPaymentFeeder

#### 2.8 Validate Data in PostgreSQL

1. Open a psql session to the BillBuddy database:
```
    docker exec -it billbuddy-postgres psql -U jbillbuddy -d jbillbuddy
```
2. View your table list. These tables were created by Hibernate mappings.
```
    jbillbuddy=> \dt
                  List of relations
     Schema |     Name      | Type  |   Owner
    --------+---------------+-------+------------
     public | Contract      | table | jbillbuddy
     public | Merchant      | table | jbillbuddy
     public | Payment       | table | jbillbuddy
     public | ProcessingFee | table | jbillbuddy
     public | User          | table | jbillbuddy
```
3. Select the content of any table. Remember to quote the table and column names:
```
    jbillbuddy=> SELECT * FROM "Merchant" ORDER BY "merchantAccountId" LIMIT 5;
     category |     feeAmount      | merchantAccountId |      receipts      | status |      name
    ----------+--------------------+-------------------+--------------------+--------+-----------------
            5 |            10.9879 |                 1 |              99.89 |      0 | Like Pace
            4 |  5.116000000000001 |                 2 | 102.32000000000001 |      0 | Konegsad
            5 |             0.7748 |                 3 |              38.74 |      0 | SomeDisk
            7 |             2.0916 |                 4 |              52.29 |      0 | Swakowsky
            0 | 2.8340999999999994 |                 5 |              94.47 |      0 | Green Head band
```
4. Count the rows in all persisted tables (counts vary from run to run):
```
    jbillbuddy=> SELECT 'User' AS "table", COUNT(*) FROM "User"
                 UNION ALL SELECT 'Merchant', COUNT(*) FROM "Merchant"
                 UNION ALL SELECT 'Contract', COUNT(*) FROM "Contract"
                 UNION ALL SELECT 'Payment', COUNT(*) FROM "Payment"
                 UNION ALL SELECT 'ProcessingFee', COUNT(*) FROM "ProcessingFee";
         table     | count
    ---------------+-------
     User          |    20
     Merchant      |    16
     Contract      |    16
     Payment       |    24
     ProcessingFee |    24
```
5. Exit with `\q`

#### 2.9 Monitoring the Mirror service

Each primary space instance replicates its operations to the mirror service over a replication channel.

In SpaceDeck, go to **Spaces** → `BillBuddy-space` → **Instances** and click the Instance ID of a PRIMARY instance.
The **Replication Statistics** panel has one section per channel: one to the backup instance (`BillBuddy-space_container1_1:BillBuddy-space`)
and one to the mirror service (`mirror-service_container:mirror-service`). Scroll down to the mirror service section:

![snapshot](./Pictures/Picture5.png)

To see the same statistics from the command line, find the primary instances:
```
$GS_HOME/bin/gs.sh space list-instances BillBuddy-space

INSTANCE ID            MODE       SUSPEND TYPE    HOST ID      CONTAINER ID
BillBuddy-space~1_1    PRIMARY    NONE            my-host      my-host~603171
BillBuddy-space~1_2    BACKUP     NONE            my-host      my-host~603174
BillBuddy-space~2_1    PRIMARY    NONE            my-host      my-host~603259
BillBuddy-space~2_2    BACKUP     NONE            my-host      my-host~603173
```
Show the replication statistics of each primary instance:
```
$GS_HOME/bin/gs.sh space info-instance --replication-stats BillBuddy-space~1_1
$GS_HOME/bin/gs.sh space info-instance --replication-stats BillBuddy-space~2_1
```
The CHANNELS section has one channel to the backup instance and one channel to the mirror service:
```
 [mirror-service_container:mirror-service]
   Channel State                                   ACTIVE
   Operation Mode                                  RELIABLE_ASYNC
   Replication Mode                                MIRROR
   ...
   Last Confirmed Key From Target                  84
   Last Key To Replicate                           84
   ...
   Total Num. Of Replicated Packets                74
```
SpaceDeck and the CLI use slightly different labels for the same fields (for example SpaceDeck *Channel state*, CLI `Channel State`):

* `Channel State` ACTIVE: the primary is connected to the mirror.
* `Total Num. Of Replicated Packets`: the number of replication packets this primary sent to the mirror.
* `Last Key To Replicate` equal to `Last Confirmed Key From Target`: the mirror has confirmed everything; no operations are waiting to be persisted.

Run the PaymentFeeder again and reopen the panel (or repeat the command) to watch the numbers grow.

#### 2.10 Compare the number of mirror operations against the overall number of POJOs you have.
Add up `Total Num. Of Replicated Packets` of the mirror channel for both primaries and compare it with the number of rows in the database tables (2.8).
Count only POJOs you persist. Can you explain why there are many more mirror operations than POJOs?
