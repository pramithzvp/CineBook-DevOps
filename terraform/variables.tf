variable "location" {
  type    = string
  default = "koreacentral"
}

variable "resource_group_name" {
  type    = string
  default = "cinebook-rg"
}

variable "vm_name" {
  type    = string
  default = "cinebook-vm"
}

variable "vm_size" {
  type    = string
  default = "Standard_B2ls_v2"
}

variable "zone" {
  type    = string
  default = "1"
}

variable "admin_username" {
  type    = string
  default = "azureuser"
}

variable "admin_ssh_cidr" {
  description = "Authorized public IP address for SSH"
  type        = string
}
