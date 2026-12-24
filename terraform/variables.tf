variable "team_name" {
  description = "Team name used in resource names and tags"
  type        = string
  default     = "sanad-zubair"
}

variable "location" {
  description = "Azure region allowed for Azure for Students"
  type        = string
  default     = "polandcentral"
}

variable "acr_name" {
  description = "Name of the container registry (letters and numbers only, unique in all of Azure)"
  type        = string
  default     = "cloudscalesanadzubair"
}

variable "node_count" {
  description = "Number of AKS nodes"
  type        = number
  default     = 2
}

variable "node_size" {
  description = "VM size of the AKS nodes (Standard_B2s is not available in our subscription)"
  type        = string
  default     = "Standard_B2als_v2"
}
