output "resource_group" {
  value = data.azurerm_resource_group.mine.name
}

output "app_name" {
  value = azurerm_linux_web_app.app.name
}

output "url" {
  value = "https://${azurerm_linux_web_app.app.default_hostname}"
}

output "deploy_command" {
  description = "Run this from the app/ folder"
  value       = "az webapp up --name ${azurerm_linux_web_app.app.name} --resource-group ${data.azurerm_resource_group.mine.name} --runtime PYTHON:3.12"
}
