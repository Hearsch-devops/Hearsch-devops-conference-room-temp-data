#!/bin/bash

# ========================================================
# Kubernetes Cleanup Script
# Removes all Kubernetes and CNI configs from the node
# Run this on all nodes (master + workers)
# ========================================================

echo "Stopping kubelet and container runtime..."
sudo systemctl stop kubelet
sudo systemctl stop docker   
sudo systemctl stop containerd
echo "Resetting kubeadm..."
sudo kubeadm reset -f

echo "Removing Kubernetes directories..."
sudo rm -rf /etc/kubernetes/
sudo rm -rf $HOME/.kube
sudo rm -rf /var/lib/etcd
sudo rm -rf /var/lib/kubelet
sudo rm -rf /etc/cni/net.d
sudo rm -rf /var/lib/cni/
sudo rm -rf /run/flannel/
sudo rm -rf /opt/cni/

echo "Restarting container runtime and kubelet..."
sudo systemctl start docker
sudo systemctl start containerd
sudo systemctl start kubelet

echo "Kubernetes cleanup complete on $(hostname)"

