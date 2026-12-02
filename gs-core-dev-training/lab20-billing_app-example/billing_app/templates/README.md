# Example Bill Payment Application

---

## Goals

1. This is an example project that simulates a bill payment application.
2. There are merchant, users and payments. The payments are randomly generated.
3. The features selected for this example will demonstrate some of the capabilities of GigaSpaces in low-latency, high performance application.
4. In addition, there will be detailed steps for deployment.

## Prerequisites

1. `JDK` - Oracle or OpenJDK, preferably version 25. GigaSpaces 18.0.1 requires Java 25.
2. [Maven](https://maven.apache.org/install.html)
3. `curl` command line client url
4. Java IDE such as [Intellij Community Edition](https://www.jetbrains.com/idea/download/)
5. Docker [installation](https://docs.docker.com/engine/install/), Docker [personal access token](https://docs.docker.com/security/for-developers/access-tokens/)
6. Kubernetes environment for example [minikube](https://minikube.sigs.k8s.io/docs/start/), but any k8s environment can work.
7. [helm](https://helm.sh/docs/intro/install/)
8. GigaSpaces installation for local testing.

---

## 1. Build

1. Run `scripts/build.sh`. This script will run mvn install and run the docker build commands. You will need to have your Docker access token ready.

## 2. Run on Kubernetes environment

1. Run `scripts-k8s/deploy-k8s.sh`  
*This will set up the helm repository, install the Manager, operator and space.*

You can verify with the following:
```
$ helm list
NAME     	NAMESPACE	REVISION	UPDATED                                	STATUS  	CHART              	APP VERSION
manager  	default  	1       	2026-12-02 15:22:16.67747036 -0500 EST 	deployed	xap-manager-18.0.1 	           
operator 	default  	1       	2026-12-02 15:22:18.435765092 -0500 EST	deployed	xap-operator-18.0.1	           
processor	default  	1       	2026-12-02 15:22:19.873355292 -0500 EST	deployed	xap-pu-18.0.1      	           
```
```
$ kubectl get all
NAME                                READY   STATUS    RESTARTS   AGE
pod/processor-xap-pu-0              1/1     Running   0          19s
pod/xap-manager-0                   1/1     Running   0          85s
pod/xap-operator-6dfd4949f7-p6gqz   1/1     Running   0          84s

NAME                          TYPE        CLUSTER-IP       EXTERNAL-IP   PORT(S)                                        AGE
service/kubernetes            ClusterIP   10.96.0.1        <none>        443/TCP                                        14d
service/manager-np            NodePort    10.110.140.247   <none>        9090:30779/TCP                                 85s
service/processor-xap-pu-hs   ClusterIP   None             <none>        <none>                                         19s
service/webhook-server        ClusterIP   10.107.156.19    <none>        8443/TCP                                       84s
service/xap-manager-hs        ClusterIP   None             <none>        2181/TCP,2281/TCP,2888/TCP,3888/TCP,4174/TCP   85s
service/xap-manager-service   ClusterIP   10.98.68.103     <none>        4174/TCP,9090/TCP                              85s

NAME                           READY   UP-TO-DATE   AVAILABLE   AGE
deployment.apps/xap-operator   1/1     1            1           84s

NAME                                      DESIRED   CURRENT   READY   AGE
replicaset.apps/xap-operator-6dfd4949f7   1         1         1       84s

NAME                                READY   AGE
statefulset.apps/processor-xap-pu   1/1     19s
statefulset.apps/xap-manager        1/1     85s
```
*The first time it is run it may take a few minutes. Continue to the next step when you see the pods are running.*

2. Run the `scripts-k8s/payment-feeder.sh`  
*This will set up the payment feeder job.*
3. Run the `scripts-k8s/rest-app.sh`  
*This will set up the rest application.*
You can verify with the following:
```
$ kubectl get all
NAME                                READY   STATUS    RESTARTS   AGE
pod/payment-feeder-s9dcs            1/1     Running   0          2m6s
pod/processor-xap-pu-0              1/1     Running   0          2m33s
pod/rest-app-57b9d985b-cctg8        1/1     Running   0          2m6s
pod/xap-manager-0                   1/1     Running   0          3m39s
pod/xap-operator-6dfd4949f7-p6gqz   1/1     Running   0          3m38s

NAME                          TYPE        CLUSTER-IP       EXTERNAL-IP   PORT(S)                                        AGE
service/kubernetes            ClusterIP   10.96.0.1        <none>        443/TCP                                        14d
service/manager-np            NodePort    10.110.140.247   <none>        9090:30779/TCP                                 3m39s
service/processor-xap-pu-hs   ClusterIP   None             <none>        <none>                                         2m33s
service/rest-app              NodePort    10.99.203.113    <none>        8080:31382/TCP                                 2m6s
service/webhook-server        ClusterIP   10.107.156.19    <none>        8443/TCP                                       3m38s
service/xap-manager-hs        ClusterIP   None             <none>        2181/TCP,2281/TCP,2888/TCP,3888/TCP,4174/TCP   3m39s
service/xap-manager-service   ClusterIP   10.98.68.103     <none>        4174/TCP,9090/TCP                              3m39s

NAME                           READY   UP-TO-DATE   AVAILABLE   AGE
deployment.apps/rest-app       1/1     1            1           2m6s
deployment.apps/xap-operator   1/1     1            1           3m38s

NAME                                      DESIRED   CURRENT   READY   AGE
replicaset.apps/rest-app-57b9d985b        1         1         1       2m6s
replicaset.apps/xap-operator-6dfd4949f7   1         1         1       3m38s

NAME                                READY   AGE
statefulset.apps/processor-xap-pu   1/1     2m33s
statefulset.apps/xap-manager        1/1     3m39s

NAME                       STATUS    COMPLETIONS   DURATION   AGE
job.batch/payment-feeder   Running   0/1           2m6s       2m6s
```

## 3. Validation on Kubernetes environment

### minikube

If running on minikube, you can get access to the service's NodePort using `minikube service <service name> --url`

| Service | Description | Command |
| ----- | ----- | -----|
| xap-manager | SpaceDeck (web UI) | `minikube service manager-np --url`|
| rest-app | Use curl to access it | `minikube service rest-app --url` |


1. Copy the xap-manager url and paste in your browser's url bar. This opens SpaceDeck, the GigaSpaces web UI.  
Click on **Spaces** | click on **processor-space**.  
You should see a list of types. See screenshot below.  
![Screenshot of types](https://github.com/GigaSpaces-ProfessionalServices/gs-core-dev-training/blob/main/gs-core-dev-training/lab20-billing_app-example/Pictures/spacedeck-types.png)

2. You can also run queries from SpaceDeck. Click on **Data Query**, select `processor-space` and run, for example, `SELECT * FROM "com.mycompany.app.model.User" LIMIT 10`
   ![Screenshot of query](https://github.com/GigaSpaces-ProfessionalServices/gs-core-dev-training/blob/main/gs-core-dev-training/lab20-billing_app-example/Pictures/spacedeck-query.png)
3. Go to `<minikube service rest-app url>/swagger-ui/index.html`. This is the REST applications's Swagger endpoint. You can use this to experiment with the REST commands.
   ![Screenshot of rest app swagger](https://github.com/GigaSpaces-ProfessionalServices/gs-core-dev-training/blob/main/gs-core-dev-training/lab20-billing_app-example/Pictures/rest_app-swagger.png)
4. Or you can check the rest application by running curl commands against it.
Visit this [page](example_curl_commands.md) for a list of curl commands that can be run.

## Other Kubernetes environment
1. To get access to SpaceDeck, `kubectl port-forward svc/xap-manager-service 9090:9090`. SpaceDeck should be available on `localhost:9090`. Check the minikube section above for notes on SpaceDeck.
2. For the rest application, `kubectl port-forward deployment/rest-app 8080:8080`.  
3. Go to `localhost:8080/swagger-ui/index.html`. This is the REST applications's Swagger endpoint. You can use this to experiment with the REST commands.
4. Alternatively, visit this [page](example_curl_commands.md) for a list of curl commands that can be run.

## 3. Run on local desktop

Start the service grid

1. In a new console window, run `scripts/service-grid.sh`  
   *This starts the GigaSpaces components such as the manager and the GSCs. The space will be deployed onto the GSCs.*
2. Deploy the space. In a new console window, run `scripts/deploy-processor.sh`  
   *This deploys the space and the server side code.*
3. Deploy the feeder. In a new console window, run `scripts/run-feeder.sh`  
   *This creates the users and the merchants. It also runs continuously, simulating payments transactions*
4. Deploy the REST application. In a new console window, run `scripts/run-rest-app.sh`  
   *The REST application is used for reporting on the bill payment application*
5. Go to `localhost:8080/swagger-ui/index.html`. This is the REST applications's Swagger endpoint. You can use this to experiment with the REST commands.
6. Alternatively, visit this [page](example_curl_commands.md) for a list of curl commands that can be run.
7. SpaceDeck, the GigaSpaces web UI, is available on `localhost:9090`. See the minikube section above for how to view the types and run queries.

## 4. Troubleshooting

##### Note 1 - minikube commands

```
# start minikube
minikube start

# stop minikube
minikube stop

# start the web based console
minikube dashboard

# delete the minikube cluster completely
minikube delete --all=true --purge=true
```

##### Note 2 - minikube image pull error
`Failed to pull image "<image name>": rpc error: code = Unknown desc = context deadline exceeded`

This happens when the image pull process is times out. The workaround is to download the image beforehand.

A suggestion is to use `minikube ssh docker pull`, for example,    
`minikube ssh docker pull <image name>`  

See: [https://github.com/kubernetes/minikube/issues/14806]

