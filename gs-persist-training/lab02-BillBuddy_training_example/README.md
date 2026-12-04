# gs-persist-training - lab02-BillBuddy_training_example

## Lab Goals

1. Experience an application deployment process.
2. Get familiar with the BillBuddy application.

## Lab Description

In this lab, we will focus on deploying the application rather than its code - this is the deployment process you will use throughout the labs from here on.

## 1. Start gs-agent and SpaceDeck

1. Navigate to `$GS_HOME/bin`.
2. Start gs-agent with a manager and 5 GSCs:

   ```
   ./gs.sh host run-agent --auto --gsc=5
   ```
3. Open SpaceDeck, the GigaSpaces web console, at http://localhost:9090. `--auto` starts it together with the grid.

## 2. Deploy BillBuddy_Space

1. Open `${GS_TRAINING_HOME}/lab02-BillBuddy_training_example` project with IntelliJ (open pom.xml).
2. Run `mvn install`:

   ```
   ${GS_TRAINING_HOME}/lab02-BillBuddy_training_example$ mvn install

   [INFO] ------------------------------------------------------------------------
   [INFO] Reactor Summary:
   [INFO] 
   [INFO] BillBuddyModel ..................................... SUCCESS [  1.025 s]
   [INFO] BillBuddy_Space .................................... SUCCESS [  0.211 s]
   [INFO] BillBuddyAccountFeeder ............................. SUCCESS [  0.217 s]
   [INFO] BillBuddyCurrentProfitDistributedExecutor .......... SUCCESS [  0.199 s]
   [INFO] BillBuddyWebApplication ............................ SUCCESS [  0.337 s]
   [INFO] BillBuddyPaymentFeeder ............................. SUCCESS [  0.205 s]
   [INFO] lab02-example ...................................... SUCCESS [  0.003 s]
   [INFO] ------------------------------------------------------------------------
   [INFO] BUILD SUCCESS
   ```
3. IntelliJ Path Variables: add `GS_LOOKUP_GROUPS` and `GS_LOOKUP_LOCATORS`.
4. Copy the `runConfigurations` directory to the `.idea` project directory.

   This will add the predefined applications to your IntelliJ IDE. The runConfigurations will be used in
   a later step to run components from the IDE.

   Restart IntelliJ.
5. Open a new terminal and navigate to `$GS_HOME/bin`:

   ```
   cd $GS_HOME/bin
   ```
6. Use the GigaSpaces CLI to deploy BillBuddy_Space:

   ```
   ./gs.sh pu deploy BillBuddy-Space ${GS_TRAINING_HOME}/lab02-BillBuddy_training_example/BillBuddy_Space/target/BillBuddy_Space.jar
   ```

   The Processing Unit is named `BillBuddy-Space`, and the space it creates is named `BillBuddy-space` (lower-case
   `s`, set in its `pu.xml`). The `gs.sh space ...` commands below take the space name.

## 3. Run BillBuddyAccountFeeder from IntelliJ

1. From the IntelliJ run configuration select BillBuddyAccountFeeder and run it. This application writes Users and Merchants to the Space.
2. Validate Users and Merchants were written to the space. In SpaceDeck go to **Spaces** -> `BillBuddy-space` ->
   **Space Types** and examine the list of classes from which objects were written to the space: 20 `User`, 16
   `Merchant` and 16 `Contract` objects. (The screenshot was taken later in the lab, with Payments already written.)

   ![Screenshot](./Pictures/Picture1.png)

   Via the CLI, `--type-stats` lists the object count per data type:

   ```
   ./gs.sh space info --type-stats BillBuddy-space
   ```
3. Query the list of Users. In SpaceDeck go to **Data Query**, select `BillBuddy-space` and run:

   ```sql
   SELECT userAccountId, name, balance, creditLimit, status FROM "com.c123.billbuddy.model.User"
   ```

   Note: the fully qualified class name is required, in double quotes.

   ![Screenshot](./Pictures/Picture2.png)

   Via the CLI:

   ```
   ./gs.sh space query --max-results=10 BillBuddy-space com.c123.billbuddy.model.User
   ```

## 4. Run BillBuddyPaymentFeeder project

The BillBuddyPaymentFeeder application creates payments by randomly choosing a user, a merchant, and an amount, and performs the initial process of a payment. This includes deposit and withdrawal updates of each party's balance appropriately. After the payment is initially processed, it is written to the space for further processing. You will be further introduced to this application in a later lesson in greater detail. A new Payment is created every second.

1. Run the BillBuddyPaymentFeeder using IntelliJ, using the same instructions as used for the BillBuddyAccountFeeder.
2. Validate Payments were written to the space: refresh **Space Types** in SpaceDeck, or query
   `"com.c123.billbuddy.model.Payment"` in **Data Query**. Via the CLI, as in Section 3:
   `./gs.sh space info --type-stats BillBuddy-space`.
3. See that a payment is actually added every second. `--operation-stats` shows the space's operation counters; run it
   a couple of times a few seconds apart and confirm `Write Count` is climbing:

   ```
   ./gs.sh space info --operation-stats BillBuddy-space
   ```

   ```
   OPERATIONS STATISTICS
   Objects Count                462
   ...
   Write Count                  472
   ```

   (The SpaceDeck **Monitoring** tab charts operations over time only when the metrics stack - InfluxDB and Grafana -
   is set up; without it the charts show "No monitoring data generated".)
4. Which object counts are increasing? Refresh **Space Types**, or run the `--type-stats` command again.

## 5. Deploy BillBuddyWebApplication project

1. Open a new terminal and navigate to `$GS_HOME/bin`.
2. Use the GigaSpaces CLI to deploy BillBuddyWebApplication:

   ```
   ./gs.sh pu deploy BillBuddyWebApplication ${GS_TRAINING_HOME}/lab02-BillBuddy_training_example/BillBuddyWebApplication/target/BillBuddyWebApplication.war
   ```
3. Validate the application is deployed. In SpaceDeck go to **Processing Units** and check that
   `BillBuddyWebApplication` (type `web`) and `BillBuddy-Space` are `intact`.

   ![Screenshot](./Pictures/Picture4.png)

   Via the CLI: `./gs.sh pu list` and confirm `BillBuddyWebApplication` shows as `INTACT`.

   ```
   ./gs.sh pu list
   ```
4. Open the application home page at http://localhost:8080/BillBuddyWebApplication/ (the web PU's default port is
   8080).

   ![Screenshot](./Pictures/Picture5.png)
5. Congratulations, you have successfully deployed the BillBuddy application. Navigate through the application pages and investigate it: click a user name to see that user's payments.
6. Undeploy the application before the next lab, in SpaceDeck (**Processing Units**, **⋮** menu -> **Undeploy**) or with
   the CLI:

   ```
   ./gs.sh pu undeploy BillBuddyWebApplication
   ./gs.sh pu undeploy BillBuddy-Space
   ```

   Stop the BillBuddyPaymentFeeder in IntelliJ as well.
