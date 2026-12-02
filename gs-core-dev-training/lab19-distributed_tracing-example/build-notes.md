**Running `TraceHelper` from the command line**

Use `-Dexec.classpathScope=runtime` with `mvn exec:java`, as shown in the README. `xap-reporter`'s Zipkin sender
(`io.zipkin.reporter2:zipkin-sender-okhttp3`) is a `runtime`-scope transitive dependency, so
`-Dexec.classpathScope=compile` fails with `NoClassDefFoundError: zipkin2/reporter/okhttp3/OkHttpSender`.
Tested with `exec-maven-plugin` 3.8.0 (older 3.6.x versions could hang on JVM exit with `runtime` scope).

As an alternative, run the class with plain `java` and the runtime classpath built by Maven:
```
mvn dependency:build-classpath -Dmdep.includeScope=runtime -Dmdep.outputFile=cp.txt
java -cp "target/classes:$(cat cp.txt)" -Dcom.gs.jini_lus.locators=localhost -Dcom.gs.jini_lus.groups=xap-18.0.1 com.gs.TraceHelper
```

`xap-reporter` is not part of the GigaSpaces installation and is not installed by `gs.sh maven install`.
Maven downloads it from the `org.openspaces` repository (https://maven-repository.openspaces.org) declared in `pom.xml`.
