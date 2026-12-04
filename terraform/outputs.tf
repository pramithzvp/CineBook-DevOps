output "public_ip_address" {
  description = "Public IP address of CineBook VM"
  value       = azurerm_public_ip.cinebook.ip_address
}

output "vm_name" {
  value = azurerm_linux_virtual_machine.cinebook.name
}

output "resource_group_name" {
  value = azurerm_resource_group.cinebook.name
}

output "ssh_command" {
  value = "ssh ${var.admin_username}@${azurerm_public_ip.cinebook.ip_address}"
}
