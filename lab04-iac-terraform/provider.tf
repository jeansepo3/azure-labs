# Tell Terraform which provider plugin to use to talk to Azure.
# Pinned to an exact version so every run behaves the same.
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "=5.0.0"
    }
  }
}

# Configure the Microsoft Azure provider.
# Authentication comes from the Azure CLI login (Cloud Shell in this lab).
provider "azurerm" {
  features {}
}
