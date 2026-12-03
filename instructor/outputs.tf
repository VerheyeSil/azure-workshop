output "tenant_id" {
  description = "Trainees need this for: az login --tenant <tenant_id>"
  value       = data.azurerm_client_config.current.tenant_id
}

output "invite_links" {
  description = "If a trainee didn't get the invite e-mail, send them their link."
  value       = { for k, v in azuread_invitation.trainee : k => v.redeem_url }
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
