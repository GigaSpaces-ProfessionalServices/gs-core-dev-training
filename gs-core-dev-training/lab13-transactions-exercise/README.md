# gs-core-dev-training - lab13-transactions-exercise

## 	Transactions

###### Lab Goals
1.  Enable Transaction processing 
2.  Practice the concept transactional operations
3.  Implement the necessary modification to make required operations transactional
4.  Learn how to monitor transactions using the REST API

###### Lab Description
This lab includes 4 exercises:
1. 	Transactional operations design. 
2.	Implement transaction operations at the client layer.
3. 	Implement transaction operations at the space layer.
4. 	Monitor transactions using the REST API.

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

1.1 Open gs-core-dev-training/lab13-transactions-exercise project with intellij (open pom.xml) <br />
1.2 Run mvn package

    ~/gs-core-dev-training/lab13-transactions-exercise$ mvn package
    
       [INFO] ------------------------------------------------------------------------
       [INFO] Reactor Summary:
       [INFO] 
       [INFO] lab13-exercise 1.0-SNAPSHOT ........................ SUCCESS [  0.863 s]
       [INFO] BillBuddyModel ..................................... SUCCESS [  5.850 s]
       [INFO] BillBuddy_Space .................................... SUCCESS [  0.532 s]
       [INFO] BillBuddyAccountFeeder ............................. SUCCESS [  0.818 s]
       [INFO] BillBuddyPaymentFeeder 1.0-SNAPSHOT ................ SUCCESS [  0.598 s]
       [INFO] ------------------------------------------------------------------------
       [INFO] BUILD SUCCESS


1.3 Copy the runConfigurations directory to the Intellij .idea directory to enable the Java Application configurations. Restart Intellij.
###### This will add the predefined Run Configuration Application to your Intellij IDE.

## 2	Transactional operations design
Review the following classes and determine if the application 
will benefit from enabling transaction for each of them. 
Explain why you think transactions would be helpful. 
Remember that transactions add performance overhead.  

![Screenshot](./Pictures/Pictures1.png)

## 3	Implement transaction operations at the client and Space
In this exercise we will enable transactional support and 
make the following feeders Transactional. Not much coding is required. <br /> 
3.1	Enable transactional support for BillBuddy_space(Hint: edit pu.xml) <br />
3.2	Implement transaction support for the ProcessingFeePollingEventContainer
        Make sure you annotate the ProcessingFeePollingEventContainer class. 

Search for comments <br />
3.3	Make PaymentFeeder transactional. <br />
a.	Enable transactional support for PaymentFeeder <br />
1.	Add Support for Spring Annotations  (pu.xml)
2.	Add a transaction manager to your space (pu.xml) <br />

b.	Make sure every single payment being created and initially 
    processed is done under a transaction. <br />
Search for //TO DO comments. <br />
Hints:
Not much editing is required. Find the method you need to annotate. 

3.4	Please specify what is needed in order to implement 
        transaction support for the MerchantFeeder.
        You are not required to do coding in this lab, 
        just specify how you should modify your code.
        Present your proposed modification to the trainer.

## 4	Monitor transactions using the REST API
4.1	Deploy your space to the service grid (stop BillBuddy_Space first if it is running in your IDE):<br />

```
$GS_HOME/bin/gs.sh service deploy BillBuddy-space ~/gs-core-dev-training/lab13-transactions-exercise/BillBuddy_Space/target/BillBuddy_Space.jar
```

4.2	Run the AccountFeeder.<br />
4.3	Run the PaymentFeeder.<br />
4.4	While the PaymentFeeder is running, list the ACTIVE transactions of the space with the REST API:

```
curl http://localhost:9090/api/v3/spaces/BillBuddy-space/transactions
```

Each entry is a transaction that is currently open. You should see transactions opened by the polling event containers in each partition
and by the PaymentFeeder. The ids change as transactions are committed and new ones start. Example output (one entry per line for readability):

```
[{"id":"6007","type":"Distributed","lease":-1,"startTime":1795114620118,"status":"Active","numberOfLockedObjects":0,"endTime":-1},
 {"id":"5007","type":"Distributed","lease":-1,"startTime":1795114620110,"status":"Active","numberOfLockedObjects":0,"endTime":-1},
 {"id":"4007","type":"Distributed","lease":-1,"startTime":1795114619089,"status":"Active","numberOfLockedObjects":0,"endTime":-1}]
```

If the list is empty (`[]`) while payments are being processed, your event containers and PaymentFeeder are not running under a transaction.
