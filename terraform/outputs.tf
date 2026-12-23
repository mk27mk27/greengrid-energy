output "resource_group_name" {
  value       = data.azurerm_resource_group.lab.name
  description = "Existing resource group used by this deployment."
}

output "vm_public_ip" {
  value       = azurerm_public_ip.app.ip_address
  description = "Use only with the approved SSH source CIDR."
}

output "vm_name" {
  value = azurerm_linux_virtual_machine.app.name
}

output "storage_account_name" {
  value = azurerm_storage_account.artifacts.name
}

output "vm_identity_principal_id" {
  value       = azurerm_linux_virtual_machine.app.identity[0].principal_id
  description = "System-assigned managed identity principal ID."
}
