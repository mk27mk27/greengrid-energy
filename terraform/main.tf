locals {
  name_prefix = "${var.project}-${var.environment}"

  common_tags = {
    Project     = "GreenGrid"
    Team        = var.team
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "random_string" "storage_suffix" {
  length  = 6
  upper   = false
  special = false
}

resource "azurerm_resource_group" "greengrid" {
  name     = "rg-${local.name_prefix}"
  location = var.location
  tags     = local.common_tags
}

resource "azurerm_virtual_network" "greengrid" {
  name                = "vnet-${local.name_prefix}"
  address_space       = ["10.20.0.0/16"]
  location            = azurerm_resource_group.greengrid.location
  resource_group_name = azurerm_resource_group.greengrid.name
  tags                = local.common_tags
}

resource "azurerm_subnet" "app" {
  name                 = "snet-${local.name_prefix}-app"
  resource_group_name  = azurerm_resource_group.greengrid.name
  virtual_network_name = azurerm_virtual_network.greengrid.name
  address_prefixes     = ["10.20.1.0/24"]
}

resource "azurerm_network_security_group" "app" {
  name                = "nsg-${local.name_prefix}"
  location            = azurerm_resource_group.greengrid.location
  resource_group_name = azurerm_resource_group.greengrid.name
  tags                = local.common_tags

  security_rule {
    name                       = "AllowSSHFromApprovedCIDR"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.ssh_allowed_cidr
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "AllowHTTP"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "AllowHTTPS"
    priority                   = 120
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  # Monitoring ports are not exposed publicly. Use an SSH tunnel or private access.
}

resource "azurerm_subnet_network_security_group_association" "app" {
  subnet_id                 = azurerm_subnet.app.id
  network_security_group_id = azurerm_network_security_group.app.id
}

resource "azurerm_public_ip" "app" {
  name                = "pip-${local.name_prefix}"
  location            = azurerm_resource_group.greengrid.location
  resource_group_name = azurerm_resource_group.greengrid.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = local.common_tags
}

resource "azurerm_network_interface" "app" {
  name                = "nic-${local.name_prefix}-01"
  location            = azurerm_resource_group.greengrid.location
  resource_group_name = azurerm_resource_group.greengrid.name
  tags                = local.common_tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.app.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.app.id
  }
}

resource "azurerm_network_interface_security_group_association" "app" {
  network_interface_id      = azurerm_network_interface.app.id
  network_security_group_id = azurerm_network_security_group.app.id
}

resource "azurerm_linux_virtual_machine" "app" {
  name                  = "vm-${local.name_prefix}-01"
  resource_group_name   = azurerm_resource_group.greengrid.name
  location              = azurerm_resource_group.greengrid.location
  size                  = var.vm_size
  admin_username        = var.admin_username
  network_interface_ids = [
    azurerm_network_interface.app.id
  ]

  disable_password_authentication = true

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.ssh_public_key
  }

  os_disk {
    name                 = "osdisk-${local.name_prefix}-01"
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  identity {
    type = "SystemAssigned"
  }

  tags = local.common_tags
}

resource "azurerm_storage_account" "artifacts" {
  # Storage account names are globally unique, lowercase, and 3–24 characters.
  name                            = "st${substr(replace(var.project, "-", ""), 0, 8)}${var.environment}${random_string.storage_suffix.result}"
  resource_group_name             = azurerm_resource_group.greengrid.name
  location                        = azurerm_resource_group.greengrid.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  allow_nested_items_to_be_public = false
  shared_access_key_enabled       = false

  blob_properties {
    versioning_enabled = true
    delete_retention_policy {
      days = 7
    }
  }

  tags = local.common_tags
}
