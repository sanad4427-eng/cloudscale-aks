# CloudScale: Containerized Web App on Azure Kubernetes Service

**Course:** Cloud Computing & DevOps Engineering, Final Project

**Repository:** https://github.com/sanad4427-eng/cloudscale-aks

## Team

| Name | Student ID | GitHub | Main work |
|---|---|---|---|
| Sanad Hewadi | 4427 | [@sanad4427-eng](https://github.com/sanad4427-eng) | Terraform, ACR, AKS, push and deploy jobs, approval gate |
| Alzubair Alojali | 4426 | [@alzubair-alojali](https://github.com/alzubair-alojali) | Web app, Dockerfile, Kubernetes manifests, build and test job, final report |

## Project description

CloudScale is a growing startup. It needs a web application that keeps working when a container or a server fails, and that can be updated without manual work.

Our solution:

1. The app runs in a **Docker** container.
2. The image is stored in a private **Azure Container Registry (ACR)**.
3. **Terraform** creates all the Azure infrastructure.
4. The app runs on **Azure Kubernetes Service (AKS)**: 2 nodes and 3 copies of the app behind a public load balancer.
5. **GitHub Actions** builds, tests and pushes the image, waits for a manual approval, then deploys it.

## Architecture

![Architecture diagram: GitHub Actions, Docker, ACR, Terraform, AKS and the load balancer](docs/architecture.svg)

1. Terraform creates the resource group, the registry, the cluster and the role that lets the cluster pull images.
2. Every push builds the Docker image and tests it.
3. A push to `main` also sends the image to ACR.
4. The workflow stops and waits for a reviewer.
5. After the approval, it deploys the new image to AKS.
6. AKS pulls the image from ACR and runs 3 pods.
7. The user opens the public IP of the load balancer, which sends the request to one of the pods.

## Repository structure

| Path | Purpose |
|---|---|
| `app/` | Web app and Dockerfile |
| `terraform/` | `providers.tf`, `variables.tf`, `main.tf`, `outputs.tf` |
| `k8s/` | `deployment.yaml` and `service.yaml` |
| `.github/workflows/ci-cd.yml` | CI/CD pipeline |
| `docs/architecture.svg` | Architecture diagram |
| `docs/Final-Report.pdf` | Final report |
| `screenshots/` | Project screenshots |
| `.gitignore` | Keeps the Terraform state and credentials out of Git |

## Web app and Docker

The app is one web page served by **nginx**. All its files are in `app/`:

| File | Purpose |
|---|---|
| `index.html` | The web page with our message: "Hello from Sanad and Zubair" |
| `nginx.conf` | Listens on port `80` and answers `/health` with `200` and the text `ok` |
| `Dockerfile` | Starts from the small `nginx:alpine` image and copies the 2 files into it |

To build and run the image locally, you need Docker Desktop:

```bash
docker build -t cloudscale-app app
docker run -d --name cloudscale -p 8085:80 cloudscale-app
```

Then open http://localhost:8085 for the page and http://localhost:8085/health for the health endpoint. Port `8085` is on the laptop and port `80` is inside the container.

To stop and delete the container:

```bash
docker rm -f cloudscale
```

![docker build finished successfully](screenshots/01-docker-build.png)

## Terraform setup

You need an Azure subscription, the Azure CLI and Terraform.

```bash
az login
cd terraform
terraform init
terraform plan
terraform apply
```

Terraform creates 4 resources:

| Resource | Name | Notes |
|---|---|---|
| Resource group | `sanad-zubair-final-rg` | Region: `polandcentral` |
| Container registry | `cloudscalesanadzubair` | Basic SKU, admin user disabled |
| AKS cluster | `sanad-zubair-aks` | 2 nodes, `Standard_B2als_v2`, Free tier |
| Role assignment | `AcrPull` | The cluster can only pull images from the registry |

The resource group, the registry and the cluster have the tags `Project = "Final"` and `StudentName = "sanad-zubair"`.

**How AKS pulls the image without a password:** the cluster has its own managed identity in Azure. Terraform gives this identity the `AcrPull` role on the registry, so there is no password to save in Kubernetes.

**Terraform state:** the state file stays on the laptop that ran `terraform apply`. It can contain sensitive values, so `.gitignore` keeps it out of the repository.

![terraform apply finished with 4 resources added](screenshots/03-terraform-apply.png)

![The registry and the cluster in the Azure Portal](screenshots/08-azure-portal.png)

![kubectl get nodes shows 2 nodes ready](screenshots/04-aks-nodes.png)

### Why the nodes are not `Standard_B2s`

The brief asks for `Standard_B2s`. This size is not available in the regions we checked with our Azure for Students subscription. We used `Standard_B2als_v2`, a newer size from the same B family with the same resources: 2 vCPUs and 4 GB of RAM.

## Kubernetes manifests

The 2 files are in `k8s/`:

| File | What it creates |
|---|---|
| `deployment.yaml` | The Deployment `cloudscale-app`: 3 replicas (pods) of the image from ACR |
| `service.yaml` | The Service `cloudscale-service`: type `LoadBalancer`, a public IP on port `80` that sends each visitor to one of the pods |

If a pod stops, the Deployment starts a new one, so there are always 3.

Kubernetes checks each pod with 2 probes. Both open `/health`:

| Probe | Question | If it fails |
|---|---|---|
| Readiness | Can the pod receive visitors? | The Service stops sending visitors to this pod |
| Liveness | Is the container still working? | Kubernetes restarts the container |

The pipeline deploys these files automatically. To deploy them by hand while the cluster is running:

```bash
az aks get-credentials --resource-group sanad-zubair-final-rg --name sanad-zubair-aks
kubectl apply -f k8s/
kubectl get pods
kubectl get service cloudscale-service
```

The last command shows the public IP of the website under `EXTERNAL-IP`.

## CI/CD pipeline

The workflow is in `.github/workflows/ci-cd.yml` and has 3 jobs. Each job starts only if the one before it succeeded.

| Job | When it runs | What it does |
|---|---|---|
| Build and test | Every push, any branch | Builds the image, starts it and checks it |
| Push to ACR | Push to `main` | Pushes the image to ACR |
| Deploy to AKS | Push to `main`, after the approval | Deploys the new image to the cluster |

### Build and test

1. Builds the Docker image from `app/`.
2. Starts a container from this image.
3. Opens `/health` and checks that the status is `200`.
4. Opens the page and checks that it shows our names.

If one of these steps fails, the job fails and the next jobs do not start. A broken image never reaches ACR.

### Push to ACR

The job logs in to Azure, builds the image and pushes it with 2 tags: the commit ID and `latest`. The commit ID shows exactly which version of the code is inside the image.

![The image in ACR with its 2 tags](screenshots/02-acr-image.png)

### Manual approval

The deploy job uses the `production` environment, which has a required reviewer. The workflow waits until the reviewer opens the run and clicks **Approve and deploy**. If the reviewer rejects it, nothing is deployed.

![The workflow waits for the approval](screenshots/07-approval-gate.png)

### Deploy to AKS

1. Logs in to Azure and connects to the cluster.
2. Puts the commit ID in `k8s/deployment.yaml` as the image tag.
3. Runs `kubectl apply -f k8s/`.
4. Waits until the 3 new pods are ready. If they do not start, the job fails.
5. Opens the public IP to check the website, then shows the address in the run summary.

![The full GitHub Actions workflow finished successfully](screenshots/06-github-actions-success.png)

![The website open in the browser with our names](screenshots/05-app-in-browser.png)

### Authentication and GitHub Secrets

| Secret | Purpose |
|---|---|
| `AZURE_CLIENT_ID` | The Azure identity used by GitHub Actions |
| `AZURE_TENANT_ID` | The Azure tenant |
| `AZURE_SUBSCRIPTION_ID` | The Azure subscription |

We do not store any Azure password. Azure trusts GitHub through **OpenID Connect (OIDC)**: GitHub gives each job a short-lived token, and Azure accepts it only from the `main` branch or the `production` environment of this repository.

The identity has only 2 roles: `AcrPush` on the registry and `Azure Kubernetes Service Cluster User Role` on the cluster.

## Stop, start and delete

The nodes cost money while the cluster is running, so we stop it when we do not need it.

```bash
# Stop
az aks stop --resource-group sanad-zubair-final-rg --name sanad-zubair-aks

# Start
az aks start --resource-group sanad-zubair-final-rg --name sanad-zubair-aks

# Check
az aks show --resource-group sanad-zubair-final-rg --name sanad-zubair-aks --query powerState.code
```

While the cluster is stopped, build, test and push to ACR still work. The deploy job and the website do not, so nobody approves a deployment during this time.

After the project discussion, we delete all the resources:

```bash
cd terraform
terraform destroy
```

## Step-by-step solution

### Infrastructure and deployment

1. Checked which regions and VM sizes our subscription allows.
2. Wrote the Terraform files and checked them with `terraform fmt`, `terraform validate` and `terraform plan`.
3. Created an Azure identity for GitHub Actions and connected it to this repository with OIDC.
4. Saved the 3 GitHub Secrets and created the `production` environment with a required reviewer.
5. Ran `terraform apply`: 4 resources added.
6. Gave the GitHub identity its 2 roles on the registry and the cluster.
7. Wrote the push and deploy jobs, and tested them with a small temporary app.
8. Merged the pull requests to `main`. The workflow pushed the image, waited for the approval, then deployed.
9. Checked the result: 2 nodes ready, 3 pods running and the website open on the public IP.
10. Stopped the cluster.

### App, Kubernetes and final deployment

1. Wrote the web page with our names, the `/health` endpoint and the Dockerfile.
2. Built the image and checked the page and `/health` in a local container.
3. Wrote the Deployment with 3 replicas and 2 probes, and the LoadBalancer Service.
4. Tested both files on a local Kubernetes cluster: 3 pods ready and the page open through the Service.
5. Wrote the build and test job. We also tested a broken copy of the app to be sure that the checks fail.
6. Opened a pull request and waited until the build and test job was green.
7. Started the cluster again and merged the pull request to `main`. The workflow tested the final image and pushed it to ACR.
8. Approved the deployment in the `production` environment. AKS replaced the old pods with 3 new ones.
9. Opened the public IP: the page shows our names and `/health` returns the status `200`.
