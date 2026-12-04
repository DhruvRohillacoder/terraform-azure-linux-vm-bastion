output "subnet_id" {
  description = "ID of the subnet used by the Linux VM."
  value       = azurerm_subnet.this.id
}

output "network_security_group_id" {
  description = "ID of the network security group associated with the VM subnet."
  value       = azurerm_network_security_group.this.id
}

output "virtual_network_id" {
  description = "ID of the virtual network."
  value       = azurerm_virtual_network.this.id
}
