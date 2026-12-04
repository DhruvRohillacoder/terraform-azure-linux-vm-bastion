output "resource_group_name" {
  description = "Name of the resource group containing the learning VM."
  value       = azurerm_resource_group.this.name
}

output "vm_name" {
  description = "Name of the Linux virtual machine."
  value       = module.linux_vm.vm_name
}

output "vm_public_ip" {
  description = "Public IP address used for restricted SSH access."
  value       = module.linux_vm.public_ip_address
}

output "ssh_command" {
  description = "SSH command template; add -i with your private-key path if it is not the default."
  value       = "ssh -i ~/.ssh/id_ed25519 ${var.admin_username}@${module.linux_vm.public_ip_address}"
}

output "network_security_group_id" {
  description = "ID of the NSG associated with the VM subnet."
  value       = module.network.network_security_group_id
}
