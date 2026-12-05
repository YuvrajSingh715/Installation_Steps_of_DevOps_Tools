======================================================================================================================
Launch Ubuntu 24 with t3.medium having min 20GB volume  [use ubuntu 24, t3.medium, 20GB mandatory, dont use ubuntu 26]

Login to Ubuntu machine: username: ubuntu

Install minikube and Kubectl and docker
======================================================================================================================

####################################################################################################################

vi minikube.sh
--------------

#!/bin/bash

# 1. Update and upgrade system
sudo apt update -y
sudo apt upgrade -y

# 2. Install required packages
sudo apt install curl wget apt-transport-https ca-certificates -y

# 3. Install Docker
sudo curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# 4. Enable and start Docker
sudo systemctl enable docker
sudo systemctl start docker

# 5. Install Minikube
curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64

sudo install minikube-linux-amd64 /usr/local/bin/minikube

# 6. Verify Minikube
minikube version

# 7. Download kubectl
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"

# 8. Download kubectl checksum
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl.sha256"

# 9. Verify kubectl checksum
echo "$(cat kubectl.sha256)  kubectl" | sha256sum --check

# 10. Install kubectl
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl

# 11. Verify kubectl
kubectl version --client

# 12. Add current user to Docker group
sudo usermod -aG docker "$USER"

# 13. Start the minikube
sudo minikube start --driver=docker --force

echo "Installation completed!"
echo "Log out and log in again before starting Minikube."


####################################################################################################################
vi termination_minikube.sh
===========================

#!/bin/bash

set -e

echo "======================================"
echo " Starting Complete Cleanup"
echo "======================================"

# 1. Delete all Minikube clusters
echo "Deleting Minikube clusters..."
minikube delete --all --purge 2>/dev/null || true

# 2. Stop Docker services
echo "Stopping Docker services..."
systemctl stop docker 2>/dev/null || true
systemctl stop docker.socket 2>/dev/null || true
systemctl stop containerd 2>/dev/null || true

# 3. Disable Docker services
echo "Disabling Docker services..."
systemctl disable docker 2>/dev/null || true
systemctl disable docker.socket 2>/dev/null || true
systemctl disable containerd 2>/dev/null || true

# 4. Remove Docker packages
echo "Removing Docker packages..."
apt purge -y docker-ce docker-ce-cli containerd.io \
docker-buildx-plugin docker-compose-plugin docker.io \
docker-compose podman-docker containerd runc || true

# 5. Remove unused packages
apt autoremove -y --purge

# 6. Remove Docker data and configurations
echo "Removing Docker data..."
rm -rf /var/lib/docker
rm -rf /var/lib/containerd
rm -rf /etc/docker
rm -rf /run/docker

# 7. Remove Minikube
echo "Removing Minikube..."
rm -f /usr/local/bin/minikube
rm -rf /root/.minikube

# 8. Remove kubectl
echo "Removing kubectl..."
rm -f /usr/local/bin/kubectl
rm -f /usr/bin/kubectl
apt purge -y kubectl || true
rm -rf /root/.kube

# 9. Remove downloaded files
echo "Removing downloaded installation files..."
rm -f get-docker.sh
rm -f minikube-linux-amd64
rm -f kubectl
rm -f kubectl.sha256

# 10. Remove Docker repository configuration
echo "Removing Docker repository..."
rm -f /etc/apt/sources.list.d/docker.list
rm -f /etc/apt/keyrings/docker.asc
rm -f /etc/apt/keyrings/docker.gpg

# 11. Update package information
apt update -y

# 12. Verify removal
echo "======================================"
echo " Verifying Removal"
echo "======================================"

command -v docker || echo "Docker: Removed"
command -v minikube || echo "Minikube: Removed"
command -v kubectl || echo "kubectl: Removed"

echo "======================================"
echo " Cleanup Completed Successfully!"
echo "======================================"
