# Part 3 live demo (instructor): the same thing you just clicked together in the portal.
# Run beforehand: terraform init (so the demo doesn't wait on downloads).

terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
  subscription_id = var.subscription_id
}

variable "subscription_id" {
  type = string
}

resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

resource "azurerm_resource_group" "demo" {
  name     = "rg-demo-code"
  location = "northeurope"
}

resource "azurerm_storage_account" "demo" {
  name                     = "stdemo${random_string.suffix.result}"
  resource_group_name      = azurerm_resource_group.demo.name
  location                 = azurerm_resource_group.demo.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  # Step 3 of the demo: uncomment, run terraform plan, see one change (~)
  # tags = {
  #   owner = "sil"
  # }
}
