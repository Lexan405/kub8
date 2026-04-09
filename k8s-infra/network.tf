# network.tf

# Сеть
resource "yandex_vpc_network" "k8s_network" {
  name = "k8s-network"
}

# Подсеть
resource "yandex_vpc_subnet" "k8s_subnet" {
  name           = "k8s-subnet"
  zone           = var.default_zone
  network_id     = yandex_vpc_network.k8s_network.id
  v4_cidr_blocks = [var.vpc_cidr]
}

# Группа безопасности для Kubernetes
resource "yandex_vpc_security_group" "k8s_sg" {
  name        = "k8s-security-group"
  network_id  = yandex_vpc_network.k8s_network.id
  description = "Security group for Kubernetes cluster"

  # Разрешить весь внутренний трафик внутри группы
  ingress {
    protocol       = "ANY"
    description    = "Allow internal traffic"
    v4_cidr_blocks = [var.vpc_cidr]
    predefined_target = "self_security_group"
  }

  # SSH доступ извне (для управления)
  ingress {
    protocol       = "TCP"
    description    = "SSH access"
    port           = 22
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  # Kubernetes API Server
  ingress {
    protocol       = "TCP"
    description    = "Kubernetes API"
    port           = 6443
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  # etcd (для HA-кластеров, но оставим для совместимости)
  ingress {
    protocol       = "TCP"
    description    = "etcd client"
    port           = 2379
    v4_cidr_blocks = [var.vpc_cidr]
  }

  ingress {
    protocol       = "TCP"
    description    = "etcd peer"
    port           = 2380
    v4_cidr_blocks = [var.vpc_cidr]
  }

  # kubelet API
  ingress {
    protocol       = "TCP"
    description    = "Kubelet API"
    port           = 10250
    v4_cidr_blocks = [var.vpc_cidr]
  }

  # NodePort Services
  ingress {
    protocol       = "TCP"
    description    = "NodePort services"
    from_port      = 30000
    to_port        = 32767
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  # Исходящий трафик
  egress {
    protocol       = "ANY"
    description    = "Allow all outbound"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}
