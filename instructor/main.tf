# Instructor setup: run this ONCE before the workshop, with your own (Owner) account.
# It creates:
#   - a shared resource group with one Foundry resource and one model deployment
#   - a guest invitation per trainee (or, as a fallback, a local account in your tenant)
#   - a resource group per trainee, with the right roles
#
# Destroy it all after the workshop with: terraform destroy

terraform {
  required_version = ">= 1.6"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 3.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "azurerm" {
  features {
    # So `terraform destroy` also removes whatever trainees left in their groups.
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
  subscription_id = var.subscription_id

  # Trainees can't register resource providers, so we do it here once.
  resource_providers_to_register = ["Microsoft.App", "Microsoft.ContainerRegistry", "Microsoft.CognitiveServices"]
}

provider "azuread" {}

locals {
  # Built-in role "Cognitive Services OpenAI User": call models, nothing else.
  openai_user_role_id = "5e0bd9bd-7b93-4f28-af87-19fc36ad61bd"
  # Built-in role "AcrPull": read images from a container registry, nothing else.
  acr_pull_role_id = "7f951dda-4ed3-4680-a7ca-43fe172d538d"
  # Built-in role "Storage Blob Data Contributor": read and write blobs (for the level 3 exercise).
  blob_contributor_role_id = "ba92f5b4-2d11-453d-a403-e96b0029c9fe"

  # Everyone gets the same resource group and roles, whether invited as a guest or given a local account.
  all_trainees = toset(concat(keys(var.trainees), keys(var.local_trainees)))
  trainee_principal_ids = merge(
    { for k, v in azuread_invitation.trainee : k => v.user_id },
    { for k, v in azuread_user.local_trainee : k => v.object_id },
  )
}

resource "random_string" "suffix" {
  length  = 5
  special = false
  upper   = false
}

# ---------------------------------------------------------------------------
# Shared: one Foundry resource + one model deployment for everyone
# ---------------------------------------------------------------------------

resource "azurerm_resource_group" "shared" {
  name     = "rg-workshop-shared"
  location = var.location
  tags     = { purpose = "azure-workshop" }
}

resource "azurerm_cognitive_account" "foundry" {
  name                  = "foundry-workshop-${random_string.suffix.result}"
  location              = azurerm_resource_group.shared.location
  resource_group_name   = azurerm_resource_group.shared.name
  kind                  = "AIServices"
  sku_name              = "S0"
  custom_subdomain_name = "foundry-workshop-${random_string.suffix.result}"

  # No API keys: everyone (people and apps) signs in with Entra ID.
  local_auth_enabled = false

  tags = { purpose = "azure-workshop" }
}

resource "azurerm_cognitive_deployment" "chat" {
  name                 = var.model_name
  cognitive_account_id = azurerm_cognitive_account.foundry.id

  model {
    format  = "OpenAI"
    name    = var.model_name
    version = var.model_version
  }

  sku {
    name     = "GlobalStandard"
    capacity = var.model_capacity # in thousands of tokens per minute, shared by everyone
  }
}

# ---------------------------------------------------------------------------
# Per trainee: guest invite or local account, own resource group, roles
# ---------------------------------------------------------------------------

resource "azuread_invitation" "trainee" {
  for_each = var.trainees

  user_email_address = each.value
  user_display_name  = each.key
  redirect_url       = "https://portal.azure.com"

  message {
    body = "You're invited to the Azure workshop. Accept this invite, then sign in at portal.azure.com."
  }
}

# Fallback when a guest invite doesn't work (address bounces, or the tenant gets
# "Invitations are blocked for this directory"): a normal account in your own tenant.
# No e-mail is sent; you hand out the username and temporary password yourself.
data "azuread_domains" "initial" {
  only_initial = true
}

resource "random_password" "local_trainee" {
  for_each = var.local_trainees

  length           = 16
  min_upper        = 2
  min_lower        = 2
  min_numeric      = 2
  min_special      = 1
  override_special = "!#%*-_"
}

resource "azuread_user" "local_trainee" {
  for_each = var.local_trainees

  user_principal_name   = "${each.key}@${data.azuread_domains.initial.domains[0].domain_name}"
  display_name          = each.value.display_name
  other_mails           = each.value.email == null ? [] : [each.value.email]
  password              = random_password.local_trainee[each.key].result
  force_password_change = true

  lifecycle {
    precondition {
      condition     = !contains(keys(var.trainees), each.key)
      error_message = "${each.key} is in both trainees and local_trainees: remove them from one."
    }
  }
}

resource "azurerm_resource_group" "trainee" {
  for_each = local.all_trainees

  name     = "rg-workshop-${each.key}"
  location = var.location
  tags     = { purpose = "azure-workshop", owner = each.key }
}

# Build anything, but only inside their own resource group.
resource "azurerm_role_assignment" "trainee_contributor" {
  for_each = local.all_trainees

  scope                = azurerm_resource_group.trainee[each.key].id
  role_definition_name = "Contributor"
  principal_id         = local.trainee_principal_ids[each.key]
  principal_type       = "User"
}

# See the shared resource group (and the Foundry resource) in the portal.
resource "azurerm_role_assignment" "trainee_shared_reader" {
  for_each = local.all_trainees

  scope                = azurerm_resource_group.shared.id
  role_definition_name = "Reader"
  principal_id         = local.trainee_principal_ids[each.key]
  principal_type       = "User"
}

# Call the model themselves (for running the app locally).
resource "azurerm_role_assignment" "trainee_openai_user" {
  for_each = local.all_trainees

  scope                = azurerm_cognitive_account.foundry.id
  role_definition_name = "Cognitive Services OpenAI User"
  principal_id         = local.trainee_principal_ids[each.key]
  principal_type       = "User"
}

# Give their web app's managed identity access to the model, and nothing more:
# they may only hand out the "Cognitive Services OpenAI User" role, only on this resource.
resource "azurerm_role_assignment" "trainee_rbac_admin_on_foundry" {
  for_each = local.all_trainees

  scope                = azurerm_cognitive_account.foundry.id
  role_definition_name = "Role Based Access Control Administrator"
  principal_id         = local.trainee_principal_ids[each.key]
  principal_type       = "User"
  condition_version    = "2.0"
  condition            = <<-EOT
    (
     (
      !(ActionMatches{'Microsoft.Authorization/roleAssignments/write'})
     )
     OR
     (
      @Request[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {${local.openai_user_role_id}}
     )
    )
    AND
    (
     (
      !(ActionMatches{'Microsoft.Authorization/roleAssignments/delete'})
     )
     OR
     (
      @Resource[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {${local.openai_user_role_id}}
     )
    )
  EOT
}

# Let their app's identity pull images from their own registry (and, for the level 3 exercise,
# write blobs to their own storage): they may only hand out these two roles, only in their own group.
resource "azurerm_role_assignment" "trainee_rbac_admin_on_own_rg" {
  for_each = local.all_trainees

  scope                = azurerm_resource_group.trainee[each.key].id
  role_definition_name = "Role Based Access Control Administrator"
  principal_id         = local.trainee_principal_ids[each.key]
  principal_type       = "User"
  condition_version    = "2.0"
  condition            = <<-EOT
    (
     (
      !(ActionMatches{'Microsoft.Authorization/roleAssignments/write'})
     )
     OR
     (
      @Request[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {${local.acr_pull_role_id}, ${local.blob_contributor_role_id}}
     )
    )
    AND
    (
     (
      !(ActionMatches{'Microsoft.Authorization/roleAssignments/delete'})
     )
     OR
     (
      @Resource[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {${local.acr_pull_role_id}, ${local.blob_contributor_role_id}}
     )
    )
  EOT
}
