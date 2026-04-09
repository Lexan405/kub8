# compute.tf

# Образ Ubuntu 20.04 LTS (family)
data "yandex_compute_image" "ubuntu_2004" {
  family = "ubuntu-2004-lts"
  folder_id = "standard-images"
}

# Мастер-нода
resource "yandex_compute_instance" "k8s_master" {
  name        = "k8s-master"
  platform_id = "standard-v3"
  zone        = var.default_zone

  resources {
    cores  = var.vm_config["master"].cores
    memory = var.vm_config["master"].memory
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu_2004.image_id
      type     = "network-hdd"
      size     = var.vm_config["master"].disk
    }
    auto_delete = true
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.k8s_subnet.id
    nat                = true  # Публичный IP для управления
    security_group_ids = [yandex_vpc_security_group.k8s_sg.id]
  }

  metadata = {
    ssh-keys = "ubuntu:${var.ssh_public_key}"
    user-data = <<-EOF
              #cloud-config
              package_update: true
              packages:
                - curl
                - wget
                - apt-transport-https
              EOF
  }

  labels = {
    k8s_role = "master"
  }
}

# Рабочие ноды (4 шт.)
resource "yandex_compute_instance" "k8s_workers" {
  count       = 4
  name        = "k8s-worker-${count.index + 1}"
  platform_id = "standard-v3"
  zone        = var.default_zone

  resources {
    cores  = var.vm_config["worker"].cores
    memory = var.vm_config["worker"].memory
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu_2004.image_id
      type     = "network-hdd"
      size     = var.vm_config["worker"].disk
    }
    auto_delete = true
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.k8s_subnet.id
    nat                = true  # Публичный IP для удобства (можно отключить)
    security_group_ids = [yandex_vpc_security_group.k8s_sg.id]
  }

  metadata = {
    ssh-keys = "ubuntu:${var.ssh_public_key}"
    user-data = <<-EOF
              #cloud-config
              package_update: true
              packages:
                - curl
                - wget
                - apt-transport-https
              EOF
  }

  labels = {
    k8s_role = "worker"
  }

  depends_on = [yandex_compute_instance.k8s_master]
}
