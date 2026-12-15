
#!/bin/bash

# =====================================================
# AWS EC2 - KUBECTL, EKSCTL, AWS CLI & ARGO CD INSTALL
# =====================================================

set -e

echo "======================================"
echo " Updating Linux Packages"
echo "======================================"

sudo yum update -y

sudo yum install -y curl wget tar gzip

# =====================================================
# STEP 1: INSTALL KUBECTL
# =====================================================

echo "======================================"
echo " Installing Kubectl"
echo "======================================"

curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"

chmod +x kubectl

sudo mv kubectl /usr/local/bin/kubectl

kubectl version --client

# =====================================================
# STEP 2: INSTALL EKSCTL
# =====================================================

echo "======================================"
echo " Installing eksctl"
echo "======================================"

curl --silent --location "https://github.com/eksctl-io/eksctl/releases/latest/download/eksctl_$(uname -s)_amd64.tar.gz" | tar xz -C /tmp

sudo mv /tmp/eksctl /usr/local/bin/

sudo chmod +x /usr/local/bin/eksctl

eksctl version

# =====================================================
# STEP 3: INSTALL AWS CLI
# =====================================================

echo "======================================"
echo " Installing AWS CLI"
echo "======================================"

if ! command -v aws &> /dev/null; then
    sudo yum install awscli -y
fi

aws --version

# =====================================================
# STEP 4: CONNECT TO EKS CLUSTER
# =====================================================

echo "======================================"
echo " Configure EKS Connection"
echo "======================================"

# UPDATE THESE VALUES BEFORE RUNNING

AWS_REGION="ap-south-1"
CLUSTER_NAME="mywebsite-eks"

aws eks update-kubeconfig \
    --region "$AWS_REGION" \
    --name "$CLUSTER_NAME"

kubectl get nodes

# =====================================================
# STEP 5: INSTALL ARGO CD
# =====================================================

echo "======================================"
echo " Installing Argo CD"
echo "======================================"

kubectl create namespace argocd \
    --dry-run=client -o yaml | kubectl apply -f -

kubectl apply -n argocd \
    -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

# =====================================================
# STEP 6: WAIT FOR ARGO CD
# =====================================================

echo "======================================"
echo " Waiting for Argo CD Pods"
echo "======================================"

kubectl wait --for=condition=Available \
    deployment --all \
    -n argocd \
    --timeout=600s

kubectl get pods -n argocd

# =====================================================
# STEP 7: EXPOSE ARGO CD USING LOAD BALANCER
# =====================================================

echo "======================================"
echo " Configuring LoadBalancer"
echo "======================================"

kubectl patch svc argocd-server \
    -n argocd \
    -p '{"spec":{"type":"LoadBalancer"}}'

# =====================================================
# STEP 8: GET ARGO CD ADMIN PASSWORD
# =====================================================

echo "======================================"
echo " Argo CD Initial Admin Password"
echo "======================================"

kubectl -n argocd get secret argocd-initial-admin-secret \
    -o jsonpath="{.data.password}" | base64 -d

echo ""

# =====================================================
# STEP 9: GET ARGO CD LOAD BALANCER URL
# =====================================================

echo "======================================"
echo " Argo CD LoadBalancer Details"
echo "======================================"

kubectl get svc argocd-server -n argocd

echo "======================================"
echo " INSTALLATION COMPLETED"
echo "======================================"

echo "Username: admin"
echo "Check LoadBalancer DNS using kubectl get svc -n argocd"
echo "Access: https://YOUR-LOAD-BALANCER-DNS"

