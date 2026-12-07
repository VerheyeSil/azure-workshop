# Trainee lab: your own AI web app on Azure Container Apps,
# without a single key or password in your code.

terraform {
  required_version = ">= 1.6"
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
  features {}
  subscription_id = var.subscription_id

  # You only have rights in your own resource group, so don't try to
  # register resource providers on the whole subscription.
  resource_provider_registrations = "none"
}

# Your resource group already exists: the instructor made it for you.
data "azurerm_resource_group" "mine" {
  name = "rg-workshop-${var.name}"
}

# Registry names are unique worldwide, so we add a few random digits.
resource "random_integer" "suffix" {
  min = 1000
  max = 9999
}

# ---------------------------------------------------------------------------
# Where your container image lives
# ---------------------------------------------------------------------------

resource "azurerm_container_registry" "acr" {
  name                = "acr${var.name}${random_integer.suffix.result}" # letters and digits only
  resource_group_name = data.azurerm_resource_group.mine.name
  location            = var.app_location
  sku                 = "Basic"
  admin_enabled       = false # no registry password: the app signs in with its identity
}

# ---------------------------------------------------------------------------
# Your app's own identity, and what it is allowed to do
# ---------------------------------------------------------------------------

resource "azurerm_user_assigned_identity" "app" {
  name                = "id-app-${var.name}"
  resource_group_name = data.azurerm_resource_group.mine.name
  location            = var.app_location
}

# Pull images from your registry.
resource "azurerm_role_assignment" "app_can_pull_images" {
  scope                = azurerm_container_registry.acr.id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_user_assigned_identity.app.principal_id
  principal_type       = "ServicePrincipal"
}

# Call the shared AI model.
resource "azurerm_role_assignment" "app_can_call_model" {
  scope                = var.foundry_id
  role_definition_name = "Cognitive Services OpenAI User"
  principal_id         = azurerm_user_assigned_identity.app.principal_id
  principal_type       = "ServicePrincipal"
}

# ---------------------------------------------------------------------------
# The app itself
# ---------------------------------------------------------------------------

resource "azurerm_container_app_environment" "env" {
  name                = "cae-workshop-${var.name}"
  resource_group_name = data.azurerm_resource_group.mine.name
  location            = var.app_location
}

resource "azurerm_container_app" "app" {
  name                         = "app-${var.name}"
  resource_group_name          = data.azurerm_resource_group.mine.name
  container_app_environment_id = azurerm_container_app_environment.env.id
  revision_mode                = "Single"

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.app.id]
  }

  registry {
    server   = azurerm_container_registry.acr.login_server
    identity = azurerm_user_assigned_identity.app.id
  }

  ingress {
    external_enabled = true
    target_port      = 80
    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }

  template {
    min_replicas = 0 # scale to zero: no cost while nobody uses it
    max_replicas = 1

    container {
      name   = "chat"
      image  = "mcr.microsoft.com/k8se/quickstart:latest" # placeholder until you build your own
      cpu    = 0.25
      memory = "0.5Gi"

      env {
        name  = "GREETING_NAME"
        value = var.name
      }
      env {
        name  = "OPENAI_ENDPOINT"
        value = var.openai_endpoint
      }
      env {
        name  = "MODEL_DEPLOYMENT"
        value = var.model_deployment
      }
      env {
        name  = "SYSTEM_PROMPT"
        value = var.system_prompt
      }
      env {
        # Tells DefaultAzureCredential which identity to use inside Azure.
        name  = "AZURE_CLIENT_ID"
        value = azurerm_user_assigned_identity.app.client_id
      }
    }
  }

  # You swap in your own image with `az containerapp update`; don't let Terraform swap it back.
  lifecycle {
    ignore_changes = [template[0].container[0].image]
  }

  depends_on = [azurerm_role_assignment.app_can_pull_images]
}
