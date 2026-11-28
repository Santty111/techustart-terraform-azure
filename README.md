# TechUStart - Infraestructura como Código en Azure con Terraform

Automatización del aprovisionamiento de un servidor web Linux (Ubuntu Server 22.04 LTS + Apache2) en Microsoft Azure aplicando buenas prácticas de DevOps e Infraestructura como Código (IaC).

## Arquitectura y Recursos Definidos (`main.tf`)
1. **Bloque de Configuración (`terraform`)**: Bloqueo de versión del proveedor `hashicorp/azurerm` (`~> 4.0`) y Terraform (`>= 1.5.0`).
2. **Proveedor (`azurerm`)**: Configurado con `features {}` y lectura dinámica de `var.subscription_id` mediante variable de entorno (`TF_VAR_subscription_id`).
3. **Grupo de Recursos (`azurerm_resource_group`)**: Contenedor lógico `rg-techustart-dev` en la región parametrizada.
4. **Red Básica**: Red virtual (`10.0.0.0/16`), subred (`10.0.1.0/24`) e IP pública estática (`Standard`).
5. **Grupo de Seguridad de Red (`azurerm_network_security_group`)**: Principio de menor privilegio abriendo únicamente el puerto `80/TCP` (HTTP) entrante.
6. **Interfaz de Red (`azurerm_network_interface`)**: Vinculación de la VM a la subred, IP pública y NSG.
7. **Máquina Virtual Linux (`azurerm_linux_virtual_machine`)**: Imagen Ubuntu Server Jammy (`22_04-lts-gen2`), autenticación por llave SSH y aprovisionamiento automático de Apache2 mediante `custom_data` codificado en Base64.
8. **Output (`vm_public_ip`)**: Impresión en consola de la dirección IP pública asignada.

## Variables (`variables.tf`)
* `azure_region`: Región de despliegue (por defecto `eastus`).
* `tamano_vm`: Tamaño de instancia (por defecto `Standard_B1s`).
* `subscription_id`: Identificador de suscripción inyectado de forma segura sin quemar credenciales en el código.

## Validación Local Ejecutada
```bash
terraform init
terraform fmt -check -diff
terraform validate

