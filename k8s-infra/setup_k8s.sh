#!/bin/bash
set -e

USER="ubuntu"
MASTER_IP="111.88.240.186"
WORKER_IPS=("111.88.247.48" "111.88.244.1" "111.88.246.68" "89.169.139.81")
SSH_FLAGS="-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=15"

echo "🚀 [1/4] Базовая настройка всех нод..."

COMMON_SETUP='
set -e
echo "  📥 Настройка ядра и CRI на $(hostname)..."
swapoff -a
sed -i "/[[:space:]]swap[[:space:]]/ s/^/#/" /etc/fstab

cat <<EOF > /etc/modules-load.d/k8s.conf
overlay
br_netfilter
EOF
modprobe overlay && modprobe br_netfilter

cat <<EOF > /etc/sysctl.d/k8s.conf
net.bridge.bridge-nf-call-iptables  = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward                 = 1
EOF
sysctl --system

apt-get update -y && apt-get install -y containerd
mkdir -p /etc/containerd
containerd config default > /etc/containerd/config.toml
sed -i "s/SystemdCgroup = false/SystemdCgroup = true/" /etc/containerd/config.toml
systemctl restart containerd

# ✅ ИСПРАВЛЕНИЕ: создаём директорию перед сохранением ключа
mkdir -p /etc/apt/keyrings
apt-get install -y apt-transport-https ca-certificates curl gpg
curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.28/deb/Release.key | gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.28/deb/ /" > /etc/apt/sources.list.d/kubernetes.list
apt-get update -y
apt-get install -y kubelet kubeadm kubectl
apt-mark hold kubelet kubeadm kubectl
systemctl enable --now kubelet
echo "  ✅ $(hostname) готова."
'

for ip in "$MASTER_IP" "${WORKER_IPS[@]}"; do
    echo "  🌐 Подключение к $ip..."
    ssh $SSH_FLAGS $USER@$ip "sudo bash -s" <<< "$COMMON_SETUP"
done

echo "🚀 [2/4] Инициализация Control Plane на мастере..."
ssh $SSH_FLAGS $USER@$MASTER_IP << 'MASTER_INIT'
set -e
sudo kubeadm init --pod-network-cidr=10.244.0.0/16
mkdir -p $HOME/.kube
sudo cp -i /etc/kubernetes/admin.conf $HOME/.kube/config
sudo chown $(id -u):$(id -g) $HOME/.kube/config
kubectl apply -f https://github.com/flannel-io/flannel/releases/latest/download/kube-flannel.yml
echo "✅ Control Plane и CNI подняты."
MASTER_INIT

sleep 20

echo "🚀 [3/4] Подключение воркер-нод..."
JOIN_CMD=$(ssh $SSH_FLAGS $USER@$MASTER_IP "sudo kubeadm token create --ttl 24h --print-join-command")
echo "  📋 Команда join: $JOIN_CMD"

for ip in "${WORKER_IPS[@]}"; do
    echo "  🔗 Подключаю $ip..."
    ssh $SSH_FLAGS $USER@$ip "sudo $JOIN_CMD"
done

echo "⏳ [4/4] Ожидание регистрации нод (30 сек)..."
sleep 30

echo "📊 Проверка кластера:"
ssh $SSH_FLAGS $USER@$MASTER_IP "kubectl get nodes -o wide"
ssh $SSH_FLAGS $USER@$MASTER_IP "echo '---'; kubectl get pods -n kube-system"

echo "🎉 Установка завершена! Сделайте скриншоты для README.md"