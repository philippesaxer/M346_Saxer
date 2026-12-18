# Werte stehen in terraform.tfvars (nicht im Repo)
variable "atlas_url" {
  description = "Cluster-URL ohne mongodb+srv://"
  type        = string
}

variable "atlas_user" {
  type = string
}

variable "atlas_password" {
  type      = string
  sensitive = true
}
