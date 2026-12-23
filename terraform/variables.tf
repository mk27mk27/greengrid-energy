variable "subscription_id" {
  description = "Azure subscription ID used for this deployment."
  type        = string
  sensitive   = true
}

variable "location" {
  description = "Azure region for GreenGrid resources."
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
  description = "Your public IP in CIDR notation, e.g. 203.0.113.10/32."
  type        = string

  validation {
    condition     = can(cidrhost(var.ssh_allowed_cidr, 0))
    error_message = "ssh_allowed_cidr must be a valid CIDR range."
  }
}

variable "vm_size" {
  description = "VM SKU available to your subscription and region."
  type        = string
  default     = "Standard_B2s"
}

variable "admin_source_cidr" {
  description = "Approved source CIDR for administrative access to Grafana."
  type        = string
  default     = "127.0.0.1/32"
}
