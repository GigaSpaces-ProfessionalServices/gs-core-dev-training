# gs-persist-training - lab01-introduction

This lab walks through installing and validating your GigaSpaces training environment, then confirms you can reach GigaSpaces' documentation and support resources online.

### Setup

1. Download GigaSpaces version 18.0.1 from the
   [Downloads](https://support2.gigaspaces.com/support/solutions/articles/60000661815-downloads) page and extract it on
   your machine. For more information see the
   [Installation Guide](https://docs.gigaspaces.com/latest/landing-pages/installation-guide.html).
2. Put the `tryme` license into the `gs-license.txt` file located at the root of the GigaSpaces installation directory.
3. Download and install IntelliJ IDEA Community:  
   https://www.jetbrains.com/idea/download
4. Go to `$GS_HOME/bin`, open `setenv-overrides.sh`, and set:  
   `JAVA_HOME` -> point to your java installation directory (GigaSpaces 18.0.1 requires Java 25)  
   `GS_LOOKUP_GROUPS` -> set any unique identifier
5. Test your GigaSpaces installation. You will start a GigaSpaces process (gs-agent) and wait to see a message that the gs-agent started successfully with groups [<your user group>].

   ```
   cd $GS_HOME/bin
   ./gs.sh host run-agent --auto --gsc=2
   ```

   Look for the following messages (your groups, host names, pids and ids will differ):

   ```
   ... INFO [com.gigaspaces.grid.gsa] - GSA started successfully with groups [xap-18.0.1] and locators [jini://localhost:4174/]
   [manager][1/1427097]  ... INFO [com.gigaspaces.grid.gsm] - GSM started successfully [groups=[xap-18.0.1], locators=[jini://localhost:4174/], service-id=...]
   [manager][1/1427097]  ... GSM INFO [com.gigaspaces.grid.gsm] - Registered GSC - [GSC pid[1427082] host[my-host/127.0.1.1] ...], total[GSCs=1, ...]
   [gsc][6/1427082]      ... GSC INFO [com.gigaspaces.grid.gsc] - Registered with GSM - [GSM pid[1427097] host[my-host/127.0.1.1]] ...
   [manager][1/1427097]  ... GSM INFO [com.gigaspaces.grid.gsm] - Registered GSC - [GSC pid[1427090] host[my-host/127.0.1.1] ...], total[GSCs=2, ...]
   [gsc][4/1427090]      ... GSC INFO [com.gigaspaces.grid.gsc] - Registered with GSM - [GSM pid[1427097] host[my-host/127.0.1.1]] ...
   ```

   If you see the above, you have successfully installed the courseware for this course.

   `--auto` also starts SpaceDeck, the GigaSpaces web console, at http://localhost:9090. It is used throughout the labs
   to look at deployed Processing Units and space data.
6. Stop the gs-agent process (2 options):  
   1. Ctrl+c
   2. `./gs.sh host kill-agent`

### Website and Online Documentation

1. Open a browser and go to the GigaSpaces site to validate internet connectivity:  
   https://www.gigaspaces.com
2. Open the technical documentation (on the site: **Resources -> Technical Documentation**):  
   https://docs.gigaspaces.com/latest/
3. Find the Developer Guide pages on persistency (Mirror Service, Space Data Source, initial load). You will use them
   in the labs that follow.
