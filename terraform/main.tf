resource "azurerm_resource_group" "cinebook" {
  name     = var.resource_group_name
  location = var.location
}

resource "azurerm_virtual_network" "cinebook" {
  name                = "cinebook-vnet"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.cinebook.location
  resource_group_name = azurerm_resource_group.cinebook.name
}

resource "azurerm_subnet" "cinebook" {
  name                 = "cinebook-subnet"
  resource_group_name  = azurerm_resource_group.cinebook.name
  virtual_network_name = azurerm_virtual_network.cinebook.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_public_ip" "cinebook" {
  name                = "cinebook-public-ip"
  location            = azurerm_resource_group.cinebook.location
  resource_group_name = azurerm_resource_group.cinebook.name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = [var.zone]
}

resource "azurerm_network_security_group" "cinebook" {
  name                = "cinebook-nsg"
  location            = azurerm_resource_group.cinebook.location
  resource_group_name = azurerm_resource_group.cinebook.name

  security_rule {
    name                       = "Allow-SSH"
    priority                   = 1001
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.admin_ssh_cidr
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Allow-CineBook-Web"
    priority                   = 1002
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "3000"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }

}

resource "azurerm_network_interface" "cinebook" {
  name                = "cinebook-nic"
  location            = azurerm_resource_group.cinebook.location
  resource_group_name = azurerm_resource_group.cinebook.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.cinebook.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.cinebook.id
  }
}

resource "azurerm_network_interface_security_group_association" "cinebook" {
  network_interface_id      = azurerm_network_interface.cinebook.id
  network_security_group_id = azurerm_network_security_group.cinebook.id
}

resource "azurerm_linux_virtual_machine" "cinebook" {
  name                = var.vm_name
  resource_group_name = azurerm_resource_group.cinebook.name
  location            = azurerm_resource_group.cinebook.location
  size                = var.vm_size
  zone                = var.zone

  admin_username                  = var.admin_username
  disable_password_authentication = true

  secure_boot_enabled = true
  vtpm_enabled        = true

  network_interface_ids = [
    azurerm_network_interface.cinebook.id
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = file("${path.module}/cinebook-azure.pub")
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
    disk_size_gb         = 32
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  custom_data = filebase64("${path.module}/cloud-init.yaml")

  depends_on = [
    azurerm_network_interface_security_group_association.cinebook
  ]

  tags = {
    Project     = "CineBook"
    Environment = "Student-DevOps"
    ManagedBy   = "Terraform"
  }
}
