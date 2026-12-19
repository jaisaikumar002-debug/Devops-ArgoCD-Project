
#!/bin/bash

# ==========================================
# Amazon Linux - DevOps and EKS Setup
# Git + Docker + kubectl + eksctl + ArgoCD
# ==========================================

# Step 1: Update packages
sudo yum update -y

# Step 2: Install Git
sudo yum install git -y

# Step 3: Install Docker
sudo yum install docker -y

# Step 4: Start Docker
sudo systemctl start docker
sudo systemctl enable docker

# Step 5: Install curl
sudo yum install curl -y

# Step 6: Install kubectl
echo "Installing kubectl..."

curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"

chmod +x kubectl

sudo mv kubectl /usr/local/bin/kubectl

# Step 7: Install eksctl
echo "Installing eksctl..."

curl -sL "https://github.com/eksctl-io/eksctl/releases/latest/download/eksctl_$(uname -s)_amd64.tar.gz" -o eksctl.tar.gz

tar -xzf eksctl.tar.gz -C /tmp

sudo mv /tmp/eksctl /usr/local/bin/eksctl

sudo chmod +x /usr/local/bin/eksctl

# Step 8: Verify installations
echo "Verifying installations..."

git --version
docker --version
kubectl version --client
eksctl version
aws --version

# Step 9: Check AWS credentials
echo "Checking AWS credentials..."

aws sts get-caller-identity

# Step 10: Create EKS cluster
echo "Creating EKS cluster..."

eksctl create cluster \
--name test \
--region ap-south-1 \
--node-type t2.medium \
--nodes 2

# Step 11: Verify EKS cluster
echo "Verifying EKS cluster..."

kubectl get nodes
kubectl get pods -A
kubectl cluster-info

# Step 12: Create ArgoCD namespace
echo "Creating ArgoCD namespace..."

kubectl create namespace argocd

# Step 13: Install ArgoCD in EKS
echo "Installing ArgoCD..."

kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

# Step 14: Install ArgoCD CLI
echo "Installing ArgoCD CLI..."

curl -sSL -o argocd \
https://github.com/argoproj/argo-cd/releases/latest/download/argocd-linux-amd64

sudo install -m 0755 argocd /usr/local/bin/argocd

rm -f argocd

# Step 15: Verify ArgoCD installation
echo "Checking ArgoCD pods..."

kubectl get pods -n argocd

# Step 16: Check ArgoCD services
kubectl get svc -n argocd

echo "=========================================="
echo "ALL INSTALLATIONS COMPLETED!"
echo "=========================================="

echo "Git, Docker, kubectl, eksctl and ArgoCD installed."

echo "To access ArgoCD, run:"
echo "kubectl port-forward svc/argocd-server -n argocd 8080:443"

echo "ArgoCD URL: https://localhost:8080"

echo "Get initial ArgoCD password using:"
echo "kubectl get secret argocd-initial-admin-secret -n argocd -o jsonpath='{.data.password}' | base64 -d; echo"
