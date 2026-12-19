
#!/bin/bash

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
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"

chmod +x kubectl

sudo mv kubectl /usr/local/bin/kubectl

# Step 7: Install eksctl
curl -sL "https://github.com/eksctl-io/eksctl/releases/latest/download/eksctl_$(uname -s)_amd64.tar.gz" -o eksctl.tar.gz

tar -xzf eksctl.tar.gz -C /tmp

sudo mv /tmp/eksctl /usr/local/bin/eksctl

sudo chmod +x /usr/local/bin/eksctl

# Step 8: Verify installations
git --version
docker --version
kubectl version --client
eksctl version
aws --version

# Step 9: Check AWS credentials
aws sts get-caller-identity

# Step 10: Create EKS cluster
eksctl create cluster \
--name test \
--region ap-south-1 \
--node-type t2.medium \
--nodes 2

# Step 11: Verify EKS cluster
kubectl get nodes
kubectl get pods -A
kubectl cluster-info
