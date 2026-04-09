# outputs.tf

output "master_public_ip" {
  description = "Public IP of master node"
  value       = yandex_compute_instance.k8s_master.network_interface.0.nat_ip_address
}

output "master_private_ip" {
  description = "Private IP of master node"
  value       = yandex_compute_instance.k8s_master.network_interface.0.ip_address
}

output "workers_public_ips" {
  description = "Public IPs of worker nodes"
  value       = yandex_compute_instance.k8s_workers[*].network_interface.0.nat_ip_address
}

output "workers_private_ips" {
  description = "Private IPs of worker nodes"
  value       = yandex_compute_instance.k8s_workers[*].network_interface.0.ip_address
}

output "ssh_connect_info" {
  description = "SSH connection commands"
  value = {
    master  = "ssh ubuntu@${yandex_compute_instance.k8s_master.network_interface.0.nat_ip_address}"
    workers = [for i, w in yandex_compute_instance.k8s_workers : "ssh ubuntu@${w.network_interface.0.nat_ip_address} # worker-${i+1}"]
  }
}
