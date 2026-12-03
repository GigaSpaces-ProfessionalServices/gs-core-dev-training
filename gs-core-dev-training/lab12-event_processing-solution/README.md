# gs-core-dev-training - lab12-event_processing-solution

##    Messaging and Event Containers

###### Lab Goals
1.  Understand the concept of Event Driven Architecture
2.  Implement an event container
3.  Implement reading information from the space using projection
4.  Monitor Event Containers
###### Lab Description
During this lab you will explore the BillBuddy application 
Event Driven Architecture and will implement 
the “Processing Fee Polling Container”. 
In this lab you will have to implement the Processing Fee Event Container. 
You will monitor events using SpaceDeck, the gs.sh CLI and the REST API, but first here is a full description of the BillBuddy Event Driven architecture. 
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

1.1 Open gs-core-dev-training/lab12-event_processing-solution project with intellij (open pom.xml) <br />
1.2 Run mvn package

    ~/gs-core-dev-training/lab12-event_processing_solution$ mvn package
    
       [INFO] ------------------------------------------------------------------------
       [INFO] Reactor Summary:
       [INFO] 
       [INFO] lab12-solution 1.0-SNAPSHOT ........................ SUCCESS [  1.493 s]
       [INFO] BillBuddyModel ..................................... SUCCESS [  8.002 s]
       [INFO] BillBuddy_Space .................................... SUCCESS [  1.290 s]
       [INFO] BillBuddyAccountFeeder ............................. SUCCESS [  1.519 s]
       [INFO] BillBuddyPaymentFeeder 1.0-SNAPSHOT ................ SUCCESS [  1.294 s]
       [INFO] ------------------------------------------------------------------------
       [INFO] BUILD SUCCESS



1.3 Copy the runConfigurations directory to the Intellij .idea directory to enable the Java Application configurations. Restart Intellij.
###### This will add the predefined Run Configuration Application to your Intellij IDE.

The BillBuddy application is managing the lifecycle of a Payment POJO. 
A Payment POJO has 3 statuses (in real payment processing applications there 
are many more statuses or, as they are usually called: Payment States). 
The 3 Payment Statuses are:
(see also com.gs.billbuddy.model.TransactionSatus and flow diagram in next page)

![Screenshot](./Pictures/Picture1.png)

The following flow diagram illustrates the Event Driven Architecture 
right after a New Payment was written to the space:

![Screenshot](./Pictures/Picture2.png)

The following is an explanation of the above diagram:
*   Payment Feeder (Simulator that creates and writes a payment every 1 second).
1.	Reads a random User.
2.	Reads a random Merchant.
3.	Update the user balance (withdraw from user).
4.	Update the Merchant receipts (deposit to merchant).
5.	Write payment object to the space.
•	Audit Polling Container.
6.	Asynchronously Takes every payments with status=“new”.
7.	Container prints the payment to an audit log and sets the 
    payment status to “audited”.
8.	writes the payment to back to the space with the new status

•	Fee Processing Polling Container
 
9.	Asynchronously Takes all payments with status=“audited”.
10.	Read merchant.
11.	Read merchant contract using space projection API 
    and calculates the merchant processing fee.
12.	Write merchant after adding the processing fee amount to merchant.feeAmount
13.	Write the processing fee object to the space and modifies the 
    payment status to “processed”.
14.	Write the payment back to the space.

## 2	Event Driven Architecture
2.1	Why is this architecture named Event Driven Architecture? <br /> 
2.2	Where do you think the code for these event containers will be located
        (which Project) and why? <br />
2.3	Can you think of a reason why an event container 
        will be located in a different location than the space it listens to? <br />

## 3	Implement a Processing Fee Polling Container
3.1	In this solution you will implement the Processing Fee Event Container. <br />

Expand BillBuddy_Space <br />
Open com.gs.billbuddy.events.ProcessingFeePollingEventContainer 

3.2	Open pu.xml <br />
a.	Add @Polling and @Notify annotations support in the pu.xml file <br />
3.3	Open com.gs.billbuddy.events.ProcessingFeePollingEventContainer <br />
a.	Add Event Container annotation. 
    Which one should be added Polling or Notify container? Why? <br />
b.	Implement the Event Template (See TODO comments for more information). <br />
c.	Implement the SpaceDataEvent (See TODO comments for more information). <br />
a.	Read the Contract data using the projection API to retrieve only 
    “transactionPercentFee” attribute. <br />
You can refer to the AuditPaymentPollingEventContainer for an example. <br />
3.4	Test your code. <br />
a.	Run BillBuddy_Space <br />
b.	Run BillBuddyAccountFeeder <br />
c.	Run BillBuddyPaymentFeeder <br />
d.	In the BillBuddy_Space console, check that both event containers handle each payment. For every payment you should see log lines like these (shortened): <br />

```
AuditPaymentPollingEventContainer - Starting AuditPaymentEventContainer SpaceDataEvent.
AuditPaymentPollingEventContainer - Payment ID: A0^1795038600080^21 Merchant ID: 13 User ID: 19 Payment Amount: 6
ProcessingFeePollingEventContainer - Starting ProcessingFeeTransaction SpaceDataEvent.
ProcessingFeePollingEventContainer - Read Merchant Id: 13 account.
ProcessingFeePollingEventContainer - Read Contract Id: 13 account.
ProcessingFeePollingEventContainer - ProcessingFeeTransaction add 3.1445000000000003 from merchant: Mazalaty
```

You will query the Payment and ProcessingFee objects in section 4, after you deploy the space to the service grid. `gs.sh space query` only finds spaces deployed to the grid, not a space running in your IDE.

## 4	Monitor Events

4.1	Deploy BillBuddy_Space to the service grid and run the Feeders. <br />

a.	First stop BillBuddy_Space if it is running in your IDE. <br />
b.	Deploy BillBuddy_Space to the service grid: <br />

```
$GS_HOME/bin/gs.sh service deploy BillBuddy-space ~/gs-core-dev-training/lab12-event_processing-solution/BillBuddy_Space/target/BillBuddy_Space.jar
```

c.	Run BillBuddyAccountFeeder (from Integrated PU Container in Intellij). <br />
d.	Run BillBuddyPaymentFeeder (from Integrated PU Container in Intellij). <br />
e.	Query Payment and see the status set to PROCESSED: <br />

Open SpaceDeck at http://localhost:9090, go to **Data Query**, select `BillBuddy-space` and run:

```
SELECT paymentId, paymentAmount, description, status FROM "com.gs.billbuddy.model.Payment"
```

![Screenshot](./Pictures/Picture3.png)

Or query from the command line:

```
$GS_HOME/bin/gs.sh space query --max-results=5 --columns=paymentAmount --columns=description --columns=status BillBuddy-space com.gs.billbuddy.model.Payment

paymentAmount    description    status
9.22             COMPUTERS      PROCESSED
23.21            GADGETS        PROCESSED
67.94            COMPUTERS      PROCESSED
54.57            COMPUTERS      PROCESSED
76.08            CLOTHES        PROCESSED
```

To look for payments that are not processed yet, add a filter: <br />

```
$GS_HOME/bin/gs.sh space query "--filter=status<>'PROCESSED'" --columns=status BillBuddy-space com.gs.billbuddy.model.Payment
```

You can also query through the REST API. This is handy for filters with spaces or several conditions: <br />

```
curl -G http://localhost:9090/api/v3/spaces/BillBuddy-space/query \
  --data-urlencode "typeName=com.gs.billbuddy.model.Payment" \
  --data-urlencode "filter=status = 'PROCESSED' AND paymentAmount > 90" \
  --data-urlencode "columns=paymentAmount,description,status" \
  --data-urlencode "maxResults=5"

{"columns":["paymentAmount","description","status"],
 "results":[{"values":["96.0","PHOTO","PROCESSED"]},
            {"values":["98.67","PHOTO","PROCESSED"]},
            {"values":["91.78","PHOTO","PROCESSED"]}],
 "hasMore":false}
```

f.	Query ProcessingFee and validate they are written to the space: <br />

In SpaceDeck **Data Query**:

```
SELECT amount, description, dependentPaymentId, status FROM "com.gs.billbuddy.model.ProcessingFee"
```

![Screenshot](./Pictures/Picture4.png)

Or from the command line:

```
$GS_HOME/bin/gs.sh space query --max-results=5 --columns=amount --columns=description --columns=dependentPaymentId --columns=status BillBuddy-space com.gs.billbuddy.model.ProcessingFee

amount                 description    dependentPaymentId     status
0.4932                 AUTOMOTIVE     A2^1795039152435^50    PROCESSED
0.14759999999999998    CLOTHES        A2^1795039152435^14    PROCESSED
2.0574                 GADGETS        A2^1795039152435^34    PROCESSED
1.3926                 GADGETS        A2^1795039152435^54    PROCESSED
6.8472                 CLOTHES        A2^1795039152435^18    PROCESSED
```

g.	Check the event container log lines of a deployed space instance. In SpaceDeck, go to **Processing Units** → `BillBuddy-space`.
Open the **⋮** menu of a PRIMARY instance and select **View Log**. Type `PollingEventContainer` in the search box and use the arrows to step through the matches: <br />

![Screenshot](./Pictures/Picture5.png)

h.	Monitor Event Containers activity. In SpaceDeck, go to **Spaces** → `BillBuddy-space` → **Event Containers**.
The table lists both polling containers with their status and the number of processed and failed events.
Use the column picker (top right of the table) to show or hide columns, such as the receive timeout or the query template.
Refresh the page a few times and watch **Processed** go up: <br />

![Screenshot](./Pictures/Picture6.png)

You can also get the statistics from the REST API. Run it a few times and watch `processedEvents` go up: <br />

```
curl http://localhost:9090/api/v3/pus/BillBuddy-space/eventContainers/statistics

{
    "POLLING": {
        "processingFeePollingEventContainer": {
            "id": "processingFeePollingEventContainer",
            "statusValue": "started",
            "processedEvents": 27,
            "failedEvents": 0,
            "consumers": 2
        },
        "auditPaymentPollingEventContainer": {
            "id": "auditPaymentPollingEventContainer",
            "statusValue": "started",
            "processedEvents": 27,
            "failedEvents": 0,
            "consumers": 2
        }
    },
    "NOTIFY": {},
    "ASYNC_POLLING": {}
}
```

To see each container's settings, such as its template and receive timeout, use `eventContainers/definitions` instead of `eventContainers/statistics`.
