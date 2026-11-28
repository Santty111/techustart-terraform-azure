variable "azure_region" {
  description = "Región de Azure donde se desplegarán los recursos de TechUStart"
  type        = string
  default     = "eastus"
}

variable "tamano_vm" {
  description = "Tamaño de la máquina virtual Linux en Azure"
  type        = string
  default     = "Standard_B1s"
}

variable "subscription_id" {
  description = "ID de la suscripción de Azure"
  type        = string
}
