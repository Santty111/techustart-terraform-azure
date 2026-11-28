# 1. Bloque de Configuración de Terraform (Bloqueo de versiones)
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

# 2. Proveedor (Provider)
provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

# 3. Grupo de Recursos
resource "azurerm_resource_group" "rg_techustart" {
  name     = "rg-techustart-dev"
  location = var.azure_region

  tags = {
    Name        = "rg-techustart-dev"
    Environment = "Development"
  }
}

# 4. Red Básica (VNet, Subred e IP Pública)
resource "azurerm_virtual_network" "vnet_techustart" {
  name                = "vnet-techustart-dev"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.rg_techustart.location
  resource_group_name = azurerm_resource_group.rg_techustart.name

  tags = {
    Name = "vnet-techustart-dev"
  }
}

resource "azurerm_subnet" "subnet_web" {
  name                 = "subnet-web-dev"
  resource_group_name  = azurerm_resource_group.rg_techustart.name
  virtual_network_name = azurerm_virtual_network.vnet_techustart.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_public_ip" "public_ip_web" {
  name                = "pip-techustart-web"
  location            = azurerm_resource_group.rg_techustart.location
  resource_group_name = azurerm_resource_group.rg_techustart.name
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = {
    Name = "pip-techustart-web"
  }
}

# 5. Grupo de Seguridad de Red (Únicamente puerto 80 HTTP entrante)
resource "azurerm_network_security_group" "nsg_web" {
  name                = "nsg-techustart-web"
  location            = azurerm_resource_group.rg_techustart.location
  resource_group_name = azurerm_resource_group.rg_techustart.name

  security_rule {
    name                       = "allow_http_inbound"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  tags = {
    Name = "nsg-techustart-web"
  }
}

# 6. Interfaz de Red (NIC) y asociación al NSG
resource "azurerm_network_interface" "nic_web" {
  name                = "nic-techustart-web"
  location            = azurerm_resource_group.rg_techustart.location
  resource_group_name = azurerm_resource_group.rg_techustart.name

  ip_configuration {
    name                          = "ipconfig-web"
    subnet_id                     = azurerm_subnet.subnet_web.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.public_ip_web.id
  }

  tags = {
    Name = "nic-techustart-web"
  }
}

resource "azurerm_network_interface_security_group_association" "nic_nsg_assoc" {
  network_interface_id      = azurerm_network_interface.nic_web.id
  network_security_group_id = azurerm_network_security_group.nsg_web.id
}

# 7. Máquina Virtual Linux (Ubuntu Server + SSH + Apache vía custom_data)
resource "azurerm_linux_virtual_machine" "vm_web" {
  name                = "vm-techustart-web"
  resource_group_name = azurerm_resource_group.rg_techustart.name
  location            = azurerm_resource_group.rg_techustart.location
  size                = var.tamano_vm
  admin_username      = "azureuser"

  network_interface_ids = [
    azurerm_network_interface.nic_web.id,
  ]

  admin_ssh_key {
    username   = "azureuser"
    public_key = file("~/.ssh/id_rsa.pub")
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  # Script Bash codificado en Base64 para instalar y arrancar Apache2
  custom_data = base64encode(<<-EOF
    #!/bin/bash
    sudo apt update -y
    sudo apt install apache2 -y
    sudo systemctl enable apache2
    sudo systemctl start apache2
  EOF
  )

  tags = {
    Name = "vm-techustart-web"
  }
}

# 8. Output: Imprimir la IP pública asignada a la VM
output "vm_public_ip" {
  description = "Dirección IP pública asignada al servidor web de TechUStart"
  value       = azurerm_public_ip.public_ip_web.ip_address
}
