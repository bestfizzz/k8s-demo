#!/bin/bash

set -e

KUBERNETES_VERSION="v1.36"
CRIO_VERSION="v1.36"

cat <<EOF | tee /etc/yum.repos.d/kubernetes.repo
[kubernetes]
name=Kubernetes
baseurl=https://pkgs.k8s.io/core:/stable:/$KUBERNETES_VERSION/rpm/
enabled=1
gpgcheck=1
gpgkey=https://pkgs.k8s.io/core:/stable:/$KUBERNETES_VERSION/rpm/repodata/repomd.xml.key
EOF

cat <<EOF | tee /etc/yum.repos.d/cri-o.repo
[cri-o]
name=CRI-O
baseurl=https://download.opensuse.org/repositories/isv:/cri-o:/stable:/$CRIO_VERSION/rpm/
enabled=1
gpgcheck=1
gpgkey=https://download.opensuse.org/repositories/isv:/cri-o:/stable:/$CRIO_VERSION/rpm/repodata/repomd.xml.key
EOF

dnf install -y container-selinux
dnf install -y cri-o kubelet kubeadm kubectl

# Restart CRI-O to apply changes

echo 'Restarting CRI-O...'
sudo systemctl enable --now crio
sudo systemctl enable --now kubelet

cat >/etc/modules-load.d/k8s.conf <<EOF
br_netfilter
EOF

cat >/etc/sysctl.d/k8s.conf <<EOF
net.bridge.bridge-nf-call-iptables = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward = 1
EOF

modprobe br_netfilter
sysctl --system

# Disable swap

swapoff -a
sed -i '/^[[:space:]]*[^#].*[[:space:]]swap[[:space:]]/s/^/#/' /etc/fstab
sudo systemctl daemon-reload

# Set SELinux in permissive mode (effectively disabling it)

sudo setenforce 0
sudo sed -i 's/^SELINUX=enforcing$/SELINUX=permissive/' /etc/selinux/config

# Config master

#kubeadm init --pod-network-cidr=10.244.0.0/16
#mkdir -p $HOME/.kube
#sudo cp -i /etc/kubernetes/admin.conf $HOME/.kube/config
#sudo chown $(id -u):$(id -g) $HOME/.kube/config
#kubectl apply -f https://github.com/flannel-io/flannel/releases/latest/download/kube-flannel.yml


#worker ( thay output init cua master vao day)

kubeadm join <ip>:6443 --token <token>
	--discovery-token-ca-cert-hash sha256:<hash>