output "cluster_name" {
  description = "Nome do cluster EKS"
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "Endpoint do API server do cluster"
  value       = module.eks.cluster_endpoint
}

output "oidc_provider_arn" {
  description = "ARN do OIDC provider (IRSA)"
  value       = module.eks.oidc_provider_arn
}

output "oidc_provider_url" {
  description = "URL do OIDC provider (IRSA)"
  value       = module.eks.oidc_provider
}

output "node_security_group_id" {
  description = "Security group dos node groups"
  value       = module.eks.node_security_group_id
}
