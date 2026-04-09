# variables.tf
variable "yc_token" {
  type        = string
  description = "OAuth-токен Yandex Cloud"
  sensitive   = true
}

variable "cloud_id" {
  type        = string
  description = "ID облака"
}

variable "folder_id" {
  type        = string
  description = "ID папки"
}

variable "default_zone" {
  type        = string
  default     = "ru-central1-a"
  description = "Зона доступности"
}

variable "vpc_cidr" {
  type        = string
  default     = "10.0.0.0/16"
  description = "CIDR блок сети"
}

variable "vm_config" {
  type = map(object({
    cores  = number
    memory = number
    disk   = number
  }))
  default = {
    master = { cores = 2, memory = 4, disk = 30 }
    worker = { cores = 2, memory = 4, disk = 30 }
  }
}

variable "ssh_public_key" {
  type        = string
  description = "Публичный SSH-ключ для доступа к ВМ"
}
