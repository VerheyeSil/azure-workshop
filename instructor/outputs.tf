output "tenant_id" {
  description = "Trainees need this for: az login --tenant <tenant_id>"
  value       = data.azurerm_client_config.current.tenant_id
}

output "invite_links" {
  description = "If a trainee didn't get the invite e-mail, send them their link."
  value       = { for k, v in azuread_invitation.trainee : k => v.redeem_url }
}

output "local_trainee_logins" {
  description = "Username and first-time password per local account. Show with: terraform output -json local_trainee_logins"
  sensitive   = true
  value = {
    for k, u in azuread_user.local_trainee : k => {
      username = u.user_principal_name
      password = random_password.local_trainee[k].result
    }
  }
}

output "trainee_tfvars" {
  description = "Paste this into the lab instructions; each trainee only adds their own name."
  value       = <<-EOT
    subscription_id  = "${var.subscription_id}"
    foundry_id       = "${azurerm_cognitive_account.foundry.id}"
    openai_endpoint  = "https://${azurerm_cognitive_account.foundry.custom_subdomain_name}.openai.azure.com/openai/v1/"
    model_deployment = "${azurerm_cognitive_deployment.chat.name}"
    location         = "${var.location}"
  EOT
}

data "azurerm_client_config" "current" {}
