# AWS EKS Deployment with Docker, Amazon ECR, Kubernetes & ArgoCD

A hands-on Cloud DevOps project demonstrating how to containerize a custom Nginx website, store the Docker image in Amazon Elastic Container Registry (ECR), and deploy it on Amazon Elastic Kubernetes Service (EKS) using Kubernetes.

## Project Overview

In this project, I built a custom website using HTML and packaged it into a Docker image using Nginx as the base image. I pushed the image to Amazon ECR and deployed the application on an AWS EKS cluster with two replicas.

Kubernetes Deployment manages the application pods, while a NodePort Service exposes the website for external access.

## Architecture

```text
                 Developer
                     |
                     v
              GitHub Repository
                     |
              Dockerfile + HTML
                     |
                     v
                Amazon EC2
              Docker Build
                     |
                     v
              Amazon ECR
             Custom App Image
                     |
                     v
              Amazon EKS
              Kubernetes
                     |
             Deployment
               (2 Pods)
                     |
                     v
              NodePort Service
                Port 30080
                     |
                     v
                Web Browser
              Custom Website
```

ArgoCD is installed in the EKS environment for GitOps-based application management and can manage the manifests stored in this GitHub repository once the ArgoCD Application is configured.

## AWS Services and Tools Used

| Technology | Purpose |
|---|---|
| AWS EC2 | Management host for Docker, AWS CLI and kubectl |
| Amazon ECR | Stores the custom Docker image |
| Amazon EKS | Managed Kubernetes cluster |
| IAM | Controls permissions for EC2 and EKS worker nodes |
| Docker | Builds and packages the application |
| Kubernetes | Deploys and manages application containers |
| ArgoCD | GitOps-based Kubernetes deployment management |
| Git & GitHub | Source code and Kubernetes manifest management |
| Nginx | Web server for hosting the custom HTML website |

## Project Configuration

| Component | Configuration |
|---|---|
| AWS Region | ap-south-1 |
| EKS Cluster | test |
| ECR Repository | myapp |
| Docker Image | myapp:latest |
| ECR Image URI | `757957162256.dkr.ecr.ap-south-1.amazonaws.com/myapp:latest` |
| Kubernetes Deployment | myapp-deployment |
| Number of Replicas | 2 |
| Kubernetes Service | myapp-service |
| Service Type | NodePort |
| NodePort | 30080 |
| Application Port | 80 |

## Repository Structure

```text
Devops-ArgoCD-Project/
│
├── Dockerfile
├── index.html
├── deployment.yml
├── service.yml
├── Installations.sh
└── README.md
```

## Implementation Steps

### 1. Create the custom website

Created a custom website using HTML and stored it in `index.html`.

### 2. Create the Dockerfile

Used the official Nginx image as the base image, removed the default Nginx website files and copied my custom HTML file into the Nginx web directory.

```dockerfile
FROM nginx:latest

RUN rm -rf /usr/share/nginx/html/*

COPY index.html /usr/share/nginx/html/index.html

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
```

### 3. Build the Docker image

Built the custom application image from the project directory.

```bash
docker build --no-cache -t myapp:latest .
```

To verify the website inside the image:

```bash
docker run --rm myapp:latest \
cat /usr/share/nginx/html/index.html
```

### 4. Create an Amazon ECR repository

Created an ECR repository named `myapp` in the `ap-south-1` region.

Authenticate Docker with Amazon ECR:

```bash
aws ecr get-login-password --region ap-south-1 | \
docker login --username AWS --password-stdin \
757957162256.dkr.ecr.ap-south-1.amazonaws.com
```

### 5. Tag and push the Docker image to ECR

Tag the locally built image:

```bash
docker tag myapp:latest \
757957162256.dkr.ecr.ap-south-1.amazonaws.com/myapp:latest
```

Push the image:

```bash
docker push \
757957162256.dkr.ecr.ap-south-1.amazonaws.com/myapp:latest
```

### 6. Configure EKS worker-node permissions

Attached the `AmazonEC2ContainerRegistryReadOnly` IAM policy to the EKS worker-node IAM role so that worker nodes can pull private images from Amazon ECR.

The EC2 management host also needs appropriate ECR permissions to push the Docker image.

### 7. Create the Kubernetes Deployment

Created `deployment.yml` to deploy the custom ECR image with two replicas.

```yaml
apiVersion: apps/v1
kind: Deployment

metadata:
  name: myapp-deployment
  labels:
    app: myapp

spec:
  replicas: 2

  selector:
    matchLabels:
      app: myapp

  template:
    metadata:
      labels:
        app: myapp

    spec:
      containers:
        - name: myapp-container
          image: 757957162256.dkr.ecr.ap-south-1.amazonaws.com/myapp:latest
          imagePullPolicy: Always

          ports:
            - containerPort: 80
```

### 8. Create the Kubernetes Service

Created `service.yml` using NodePort to expose the application.

```yaml
apiVersion: v1
kind: Service

metadata:
  name: myapp-service

spec:
  type: NodePort

  selector:
    app: myapp

  ports:
    - port: 80
      targetPort: 80
      nodePort: 30080
      protocol: TCP
```

### 9. Deploy the application to EKS

Apply the Kubernetes manifests:

```bash
kubectl apply -f deployment.yml
kubectl apply -f service.yml
```

Check the pods:

```bash
kubectl get pods
```

Check the Deployment:

```bash
kubectl get deployment
```

Check the Service:

```bash
kubectl get svc
```

Check Service endpoints:

```bash
kubectl get endpoints myapp-service
```

### 10. Update the application image

When the custom website was updated, I rebuilt the Docker image, pushed it to ECR and restarted the Kubernetes Deployment.

```bash
docker build --no-cache -t myapp:latest .

docker tag myapp:latest \
757957162256.dkr.ecr.ap-south-1.amazonaws.com/myapp:latest

docker push \
757957162256.dkr.ecr.ap-south-1.amazonaws.com/myapp:latest
```

Restart the Deployment:

```bash
kubectl rollout restart deployment myapp-deployment
```

Verify the rollout:

```bash
kubectl rollout status deployment myapp-deployment
```

### 11. ArgoCD and GitOps

ArgoCD is installed in the EKS environment.

For GitOps-based management, configure an ArgoCD Application with:

- Repository: `https://github.com/jaisaikumar002-debug/Devops-ArgoCD-Project.git`
- Target revision: `main`
- Application path: `.`
- Destination namespace: `default`

Once configured, ArgoCD can monitor the GitHub repository and synchronize Kubernetes manifests with the EKS cluster.

For image updates, commit the updated Kubernetes manifest to GitHub and synchronize the ArgoCD Application.

## Application Access

The application is exposed through Kubernetes NodePort.

```text
http://<WORKER-NODE-PUBLIC-IP>:30080
```

Ensure the worker-node security group allows inbound TCP traffic on port `30080` from your intended client IP range.

## Expected Results

- Custom HTML website successfully packaged into a Docker image.
- Docker image uploaded to Amazon ECR.
- EKS worker nodes authorized to pull the private image.
- Two application pods managed by Kubernetes Deployment.
- NodePort Service exposing the application on port `30080`.
- Kubernetes rollout available for application updates.
- ArgoCD installed for GitOps integration.

## Key Learning Outcomes

- Docker image creation using a custom Dockerfile.
- Amazon ECR repository creation, authentication and image management.
- IAM permissions for EC2 and EKS worker nodes.
- EKS cluster and Kubernetes workload management.
- Kubernetes Deployments, ReplicaSets, Pods and Services.
- NodePort networking and application exposure.
- Rolling restarts and deployment verification.
- ArgoCD installation and GitOps workflow fundamentals.

## Project Links

**GitHub Repository:**  
https://github.com/jaisaikumar002-debug/Devops-ArgoCD-Project

**Technologies:** AWS | EC2 | ECR | EKS | Docker | Kubernetes | ArgoCD | IAM | Linux | GitHub

---

Built as part of my hands-on learning and practical implementation in AWS Cloud and DevOps.
