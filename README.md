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
