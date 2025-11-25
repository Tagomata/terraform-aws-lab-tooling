variable "github_oidc_thumbprint" {
  type        = string
  description = "Thumbprint del certificado de Github"
}

variable "region" {
  type        = string
  default     = "us-east-2"
  description = "Región de AWS"
}