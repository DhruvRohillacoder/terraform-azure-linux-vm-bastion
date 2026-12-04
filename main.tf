resource "azurerm_resource_group" "this" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

module "network" {
  source = "./modules/network"

  name_prefix         = var.vm_name
  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location
  address_space       = ["10.0.0.0/16"]
  subnet_cidr         = "10.0.1.0/24"
  admin_source_cidr   = var.admin_source_cidr
  tags                = var.tags
}

module "linux_vm" {
  source = "./modules/linux_vm"

  vm_name                  = var.vm_name
  vm_size                  = var.vm_size
  resource_group_name      = azurerm_resource_group.this.name
  location                 = azurerm_resource_group.this.location
  subnet_id                = module.network.subnet_id
  admin_username           = var.admin_username
  admin_ssh_public_key     = var.admin_ssh_public_key
  tags                     = var.tags
}
