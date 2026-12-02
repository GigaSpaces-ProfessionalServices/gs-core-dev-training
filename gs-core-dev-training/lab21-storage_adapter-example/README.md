# gs-core-dev-training - lab21-storage_adapter-example

## Property Storage Adapter
Because GigaSpaces stores data in memory, large properties such as XML documents, JSON payloads, or binary blobs can consume significant heap space.  
A Property Storage Adapter lets you store a single property in a transformed form (compressed, encrypted, or binary) while the rest of the application continues to work with the original Java type.  
The adapter is transparent: GigaSpaces calls `toSpace()` on every write and `fromSpace()` on every read, so no changes are needed in the feeder or query code.
---
###### Lab Goals
1. Get familiar with the GigaSpaces Property Storage Adapter feature.
2. Understand how a custom adapter controls serialization and storage of a space entry property.
3. Write and read `OrderDocument` entries whose XML payload is stored in compressed form using `CompressedXmlPropertiesAdapter`.


###### Lab Description

This lab demonstrates the `@SpacePropertyStorageAdapter` annotation, which lets a custom `PropertyStorageAdapter` control how a specific property is serialized before it is written to the space and deserialized when it is read back.  
`CompressedXmlPropertiesAdapter` stores `XmlProperty` objects as DEFLATE-compressed bytes, reducing memory usage for large XML payloads.  
`XmlProperty` holds both the raw XML string and a parsed `Map<String, Object>` of properties to support query access without decompressing the full payload.


## Lab setup
Make sure you restart the service grid (or at least undeploy all Processing Units: list them with `./gs.sh service list` and remove each one with `./gs.sh service undeploy <name>`).

1. Start the demo:  
   Go to `$GS_HOME/bin`  
   Run `./gs.sh demo` or `gs.bat demo`

   *This starts an agent, manager, 4 gscs, restv3 and the webui. It also deploys a space named 'demo' with 2 partitions and 1 backup apiece.*
2. Open the gs-core-dev-training/lab21-storage_adapter-example project with IntelliJ (open pom.xml)
3. Run `mvn compile`

## Examine the code

The lab has three modules:

| Module | Classes | Purpose |
|--------|---------|---------|
| `adapters` | `CompressedXmlPropertiesAdapter`, `XmlProperty`, `XmlParser` | Storage adapter and the property type it manages |
| `model` | `OrderDocument` | Space POJO |
| `feeder` | `DataGen` | Writes and reads `OrderDocument` entries |

Key classes to investigate:

- **`OrderDocument`** - `@SpaceClass` with `@SpacePropertyStorageAdapter(CompressedXmlPropertiesAdapter.class)` on `getOrderData()`. The `orderData` field is transparently compressed on write and decompressed on read.
- **`CompressedXmlPropertiesAdapter`** - extends `PropertyStorageAdapter`; implements `toSpace()` (compress) and `fromSpace()` (decompress).
- **`XmlProperty`** - holds the XML string and a parsed `Map<String, Object>` of properties for indexed query access.
- **`XmlParser`** - converts an XML string into a nested `Map<String, Object>`.
- **`DataGen`** - writes 1000 `OrderDocument` entries and reads one back. The field-level queries in `readData()` are commented out because they query `orderDataKeyProps`, which `DataGen` does not populate yet.

## Run DataGen

In `DataGen.main()`, uncomment `writeData` to populate the space, then re-run with it commented out to exercise the read queries.

###### Option 1 - Using Maven CLI:

`cd ~/gs-core-dev-training/lab21-storage_adapter-example/feeder`

`mvn exec:java -D"exec.mainClass"="com.gs.DataGen" -Dexec.classpathScope=compile -Dcom.gs.jini_lus.locators=localhost`

After `BUILD SUCCESS`, Maven may print a `NoClassDefFoundError` for an `org.burningwave` class. It comes from a shutdown thread and can be ignored.

###### Option 2 - Using IntelliJ:

1. Copy the entire `runConfigurations` folder and its contents from this project, into the `.idea` directory. You may need to restart IntelliJ.
2. Make sure the `GS_LOOKUP_LOCATORS` and `GS_LOOKUP_GROUPS` environment variables are set correctly.  
   For example, `GS_LOOKUP_LOCATORS=localhost` and `GS_LOOKUP_GROUPS=xap-18.0.1`.

   The `DataGen` run configuration has VM options that reference these environment variables:  
   `-Dcom.gs.jini_lus.locators=${GS_LOOKUP_LOCATORS}` and `-Dcom.gs.jini_lus.groups=${GS_LOOKUP_GROUPS}`.

   Please see the [gs-core-dev-training README.md](https://github.com/GigaSpaces-ProfessionalServices/gs-core-dev-training/blob/main/gs-core-dev-training/README.md) for setting path values (environment variables in File | Settings | Appearance & Behavior | Path Values) used when running within IntelliJ.
3. Build the project: `mvn package`
4. Run `DataGen` from the IntelliJ run configurations.

## Verify the results

Open the GigaSpaces web UI (SpaceDeck) at `http://localhost:9090` and go to **Data → Data Query**. Select the `demo` space and run `SELECT * FROM "com.gs.OrderDocument" LIMIT 10` to confirm that `OrderDocument` entries are present.  
The `orderData` column shows `CompressedMarshObject [... bytes]`: the field is stored as compressed bytes in the space, and the adapter transparently decompresses it when your application reads it.

![Screenshot](./Pictures/Picture1.png)

## Online documentation
See: https://docs.gigaspaces.com/latest/dev-java/property-storage-adaptor.html
