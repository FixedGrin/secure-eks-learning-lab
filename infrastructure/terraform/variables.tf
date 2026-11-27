variable "region" {
  type    = string
  default = "ap-southeast-2"
}

variable "account_id" {
  type = string
  validation {
    condition     = can(regex("^[0-9]{12}$", var.account_id))
    error_message = "Provide your intended AWS account ID."
  }
}

variable "admin_cidr" {
  type = string
  validation {
    condition     = can(cidrnetmask(var.admin_cidr)) && endswith(var.admin_cidr, "/32")
    error_message = "Provide your public IPv4 address as a /32 CIDR."
  }
}

variable "kubernetes_version" {
  type        = string
  description = "Choose a version in EKS standard support using aws eks describe-cluster-versions."
}

variable "enable_nodes" {
  type    = bool
  default = true
}
