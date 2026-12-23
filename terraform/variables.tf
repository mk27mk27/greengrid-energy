variable "subscription_id" {
  description = "Azure subscription ID used for this deployment."
  type        = string
  sensitive   = true
}

variable "resource_group_name" {
  description = "Existing training resource group; Terraform does not create or delete it."
  type        = string
  default     = "RG-Birlasoft17"
}

variable "location" {
  description = "Azure region. Must match the existing resource group's location."
  type        = string
  default     = "Central India"
}

variable "project" {
  type    = string
  default = "greengrid"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "team" {
  type    = string
  default = "solo"
}

variable "admin_username" {
  description = "Linux administrator username. Use SSH keys, not passwords."
  type        = string
  default     = "azureadmin"
}

variable "ssh_public_key" {
  description = "Public SSH key content. Never provide a private key."
  type        = string
}

variable "ssh_allowed_cidr" {
  description = "Operator public IP in CIDR notation, e.g. 203.0.113.10/32."
  type        = string

  validation {
    condition     = can(cidrhost(var.ssh_allowed_cidr, 0))
    error_message = "ssh_allowed_cidr must be a valid CIDR range."
  }
}

variable "vm_size" {
  description = "VM SKU available to the subscription in the selected region."
  type        = string
  default     = "Standard_B2s"
}
