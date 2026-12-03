# Trainee lab: your own web app on Azure that talks to an AI model,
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

# Web app names are unique worldwide, so we add a few random digits.
resource "random_integer" "suffix" {
  min = 1000
  max = 9999
}

resource "azurerm_service_plan" "plan" {
  name                = "plan-workshop-${var.name}"
  resource_group_name = data.azurerm_resource_group.mine.name
  location            = var.app_location # may differ from the resource group's region
  os_type             = "Linux"
  sku_name            = "B1" # smallest paid tier, about 2 cents an hour
}

resource "azurerm_linux_web_app" "app" {
  name                = "app-workshop-${var.name}-${random_integer.suffix.result}"
  resource_group_name = data.azurerm_resource_group.mine.name
  location            = var.app_location # may differ from the resource group's region
  service_plan_id     = azurerm_service_plan.plan.id

  # An identity for the app itself, so it can sign in without a password.
  identity {
    type = "SystemAssigned"
  }

  site_config {
    application_stack {
      python_version = "3.12"
    }
  }

  app_settings = {
    SCM_DO_BUILD_DURING_DEPLOYMENT = "true" # install requirements.txt on deploy
    GREETING_NAME                  = var.name
    OPENAI_ENDPOINT                = var.openai_endpoint
    MODEL_DEPLOYMENT               = var.model_deployment
  }
}

# Let the app's identity call the model. This is the only role you are allowed to hand out.
resource "azurerm_role_assignment" "app_can_call_model" {
  scope                = var.foundry_id
  role_definition_name = "Cognitive Services OpenAI User"
  principal_id         = azurerm_linux_web_app.app.identity[0].principal_id
  principal_type       = "ServicePrincipal"
}
