output "resource_group" {
  value = data.azurerm_resource_group.mine.name
}

output "url" {
  value = "https://${azurerm_container_app.app.ingress[0].fqdn}"
}

output "app_name" {
  value = azurerm_container_app.app.name
}

output "acr_name" {
  value = azurerm_container_registry.acr.name
}

output "acr_login_server" {
  value = azurerm_container_registry.acr.login_server
}
