# Resource group: every Azure resource lives inside one.
resource "azurerm_resource_group" "rg" {
  name     = "rg-lab04-tf-nygjevie"
  location = "East US"
}

# Virtual network. Referencing the resource group's attributes creates an
# implicit dependency, so Terraform always builds the resource group first.
resource "azurerm_virtual_network" "vnet" {
  name                = "vnet-terraform"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  address_space       = ["10.0.0.0/16"]
}

# Subnet: 10.0.1.0/24 is a slice of the 10.0.0.0/16 VNet address space.
resource "azurerm_subnet" "subnet" {
  name                 = "snet-backend"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.1.0/24"]
}

# Network security group, added in a second change to practice
# plan -out / apply on an existing deployment.
# Created empty; rules would be added for a real workload.
resource "azurerm_network_security_group" "nsg" {
  name                = "nsg-web"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}
