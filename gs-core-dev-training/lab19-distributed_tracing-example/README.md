# gs-core-dev-training - lab19-distributed_tracing-example

## Distributed Tracing (OpenTelemetry + Zipkin)

###### Lab Goals
1. Get familiar with Distributed Tracing using OpenTelemetry. Distributed tracing can be used to improve performance and code efficiency.
2. Install and set up Zipkin as the tracing backend.
3. Use GigaSpaces with OpenTelemetry-based distributed tracing activated.


###### Lab Description
This lab includes the needed instructions and code to activate and use distributed tracing with GigaSpaces.  
GigaSpaces uses the OpenTelemetry API for tracing and supports Zipkin as the built-in tracing backend via `ZipkinTracerBean`.  
Because GigaSpaces uses the vendor-agnostic OpenTelemetry API, it's possible to configure other OpenTelemetry-compatible exporters (such as Jaeger or OTLP) by registering the appropriate SDK exporter directly.
- Note: GigaSpaces does not provide a built-in bean for these.
- OpenTelemetry support was added in GigaSpaces version 17.2.0.


## Lab setup
Make sure you restart the service grid (or at least undeploy all Processing Units: list them with `./gs.sh service list` and remove each one with `./gs.sh service undeploy <name>`).

1. Start the demo:  
   Go to `$GS_HOME/bin`  
   Run `./gs.sh demo` or `gs.bat demo`

   *This starts an agent, manager, 4 gscs, restv3 and the webui. It also deploys a space named 'demo' with 2 partitions and 1 backup apiece.*
2. Open the gs-core-dev-training/lab19-distributed_tracing-example project with IntelliJ (open pom.xml)
3. Run `mvn compile`

## Install and Set Up Zipkin
###### Option 1 - Run the Zipkin Docker container 
`docker run -d -p 9411:9411 openzipkin/zipkin`

###### Option 2 - Download and run the Zipkin self-contained executable jar
1. `curl -sSL https://zipkin.io/quickstart.sh | bash -s` 
2. `java -jar zipkin.jar`

![snapshot](Pictures/Picture1.png)

## Examine the code

Expand src -> main -> java -> com.gs -> `TraceHelper.java` and investigate the code.

## Run TraceHelper main
Perform GigaSpace operations when Zipkin is enabled.  
###### Option 1 - Using Maven CLI:

`cd ~/gs-core-dev-training/lab19-distributed_tracing-example`

`mvn exec:java -D"exec.mainClass"="com.gs.TraceHelper" -Dexec.classpathScope=runtime -Dcom.gs.jini_lus.locators=localhost`

Use `runtime` scope: the Zipkin sender is a runtime dependency, so `compile` scope fails with `NoClassDefFoundError: zipkin2/reporter/okhttp3/OkHttpSender`. After `BUILD SUCCESS`, Maven may print a `NoClassDefFoundError` for an `org.burningwave` class. It comes from a shutdown thread and can be ignored. See [build-notes.md](build-notes.md) for running the class with plain `java` instead.

###### Option 2 - Using IntelliJ:

1. Copy the entire `runConfigurations` folder and its contents from this project, into the `.idea` directory. You will need to restart IntelliJ.
2. Make sure the `GS_LOOKUP_LOCATORS` and `GS_LOOKUP_GROUPS` environment variables are set correctly.  
   For example, the `GS_LOOKUP_LOCATORS=localhost` and `GS_LOOKUP_GROUPS=xap-18.0.1`.

   In each of the IntelliJ run configurations, there will be VM options that will reference these environment variables.

   For example,  
   `-Dcom.gs.jini_lus.locators=${GS_LOOKUP_LOCATORS}` and `-Dcom.gs.jini_lus.groups=${GS_LOOKUP_GROUPS}`.

   Please see the [gs-core-dev-training README.md](https://github.com/GigaSpaces-ProfessionalServices/gs-core-dev-training/blob/main/gs-core-dev-training/README.md) for setting path values (environment variables in File | Settings | Appearance & Behavior | Path Values) used when running within IntelliJ.
3. Build the project: `mvn package`

## Login to Zipkin console and verify the results
1. Open http://localhost:9411 in a browser.

2. Click **RUN QUERY** (service name `test`) to list the recent traces:

![snapshot](Pictures/Picture2.png)

3. Click **SHOW** on a trace to see its spans. The `write` and `read` spans created by `TraceHelper` contain the spans GigaSpaces creates automatically (`gigaspaces:write`, `gigaspaces:read` and one `gigaspaces:partition_execute` per partition):

![snapshot](Pictures/Picture3.png)

## Online documentation
See: https://docs.gigaspaces.com/latest/admin/admin-distributed-tracing.html