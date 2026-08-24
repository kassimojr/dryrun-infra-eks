variable "aws_region" {
  description = "Região AWS"
  type        = string
  default     = "us-east-1"
}

variable "state_bucket" {
  description = "Bucket S3 do estado remoto do Terraform (dryrun-terraform-state-<account_id>)"
  type        = string
}

variable "cluster_name" {
  description = "Nome do cluster EKS"
  type        = string
  default     = "dryrun-eks"
}

variable "cluster_version" {
  description = "Versão do Kubernetes do cluster EKS"
  type        = string
  default     = "1.31"
}

variable "node_instance_type" {
  description = "Tipo de instância do managed node group"
  type        = string
  default     = "t3.large"
}

variable "node_group_min_size" {
  description = "Tamanho mínimo do node group"
  type        = number
  default     = 2
}

variable "node_group_desired_size" {
  description = "Tamanho desejado do node group"
  type        = number
  default     = 2
}

variable "node_group_max_size" {
  description = "Tamanho máximo do node group"
  type        = number
  default     = 4
}
