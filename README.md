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
| `screenshots/` | Project screenshots |
| `.gitignore` | Keeps the Terraform state and credentials out of Git |

## Web app and Docker

_To be completed in #9._
