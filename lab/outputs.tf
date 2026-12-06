output "resource_group" {
  value = data.azurerm_resource_group.mine.name
}

output "url" {
  value = "https://${azurerm_container_app.app.ingress[0].fqdn}"
}

output "build_command" {
  description = "Step 1 of deploying: build your image in Azure (run from the lab folder)"
  value       = "az acr build --registry ${azurerm_container_registry.acr.name} --image chat-app:v1 ./app"
}

output "update_command" {
  description = "Step 2 of deploying: point your app at the new image"
  value       = "az containerapp update --name ${azurerm_container_app.app.name} --resource-group ${data.azurerm_resource_group.mine.name} --image ${azurerm_container_registry.acr.login_server}/chat-app:v1"
}
