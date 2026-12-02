# gs-core-dev-training - lab17-custom_aggregator-example

---

## Custom Aggregation Example
###### Goals
1. Understand custom aggregation.
2. Learn how to use index data in a custom aggregator.

###### What are aggregations
`count`, `sum`, `avg`, `min`, `max`, `order by` and `group by` are examples of built-in aggregations.
An aggregation goes over the data of a specific table that matches a condition, and gathers information from it.
When possible, indexes and counters are used to optimize performance.
Because GigaSpaces is a distributed in-memory data grid, an aggregation is performed on the server side in each partition,
and the partition results are reduced in the client. Several aggregations can be sent together in an `AggregationSet`.

###### GigaSpace API for aggregation
```java
<T> AggregationResult aggregate(ISpaceQuery<T> query, AggregationSet aggregationSet, ReadModifiers readModifiers)
```

Aggregations are also used implicitly by some queries, for example an `SQLQuery`:
```java
SQLQuery<Person> query = new SQLQuery<>(Person.class, "age >= ? ORDER BY firstName");
```

or a JDBC V3 query:
```sql
SELECT SUM(amount) AS total FROM table1
```

###### What are custom aggregations
When needed, you can define your own custom aggregation by extending `SpaceEntriesAggregator`.
In this example, `CustomInAggregator` extends `AbstractPathAggregator`, which extends `SpaceEntriesAggregator` and adds common functionality for aggregations based on a single field.

###### Instructions

1. Start the demo:  
   Go to `$GS_HOME/bin`  
   Run `./gs.sh demo` or `gs.bat demo`

   *This starts an agent, manager, 4 gscs and the webui. It also deploys a space named 'demo' with 2 partitions and 1 backup apiece.*
2. Change the gigaspaces.version in the `pom.xml` and correct the space name in all main() programs, if needed.
3. Copy the entire `runConfigurations` folder and its contents from this project, into the `.idea` directory. You may need to restart Intellij.
4. Make sure the `GS_LOOKUP_LOCATORS` and `GS_LOOKUP_GROUPS` environment variables are set correctly.  
   For example, the `GS_LOOKUP_LOCATORS=localhost` and `GS_LOOKUP_GROUPS=xap-18.0.1`.
   
   In each of the Intellij run configurations, there will be VM options that will reference these environment variables.     

   For example,  
   `-Dcom.gs.jini_lus.locators=${GS_LOOKUP_LOCATORS}` and `-Dcom.gs.jini_lus.groups=${GS_LOOKUP_GROUPS}`.

   Please see the [gs-core-dev-training README.md](https://github.com/GigaSpaces-ProfessionalServices/gs-core-dev-training/blob/main/gs-core-dev-training/README.md) for setting path values (environment variables in File | Settings | Appearance & Behavior | Path Values) used when running within Intellij.  
5. Build the project: `mvn package`
6. Run DataGen to write data to the space.
7. Go over the `CustomInAggregator` code.
8. Run TestInAggregator.

**Note:** You don't need a custom aggregation for `IN` in a real application, as this example does: by default, an `IN` condition already uses the index.
