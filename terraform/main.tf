module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "20.31.6"

  cluster_name    = var.cluster_name
  cluster_version = var.cluster_version

  vpc_id     = local.vpc_id
  subnet_ids = local.private_subnet_ids

  # OIDC provider para IRSA (roles das apps ficam nos repos das apps)
  enable_irsa = true

  # Logging do control plane para CloudWatch (api, audit)
  cluster_enabled_log_types = ["api", "audit"]

  cluster_endpoint_public_access = true

  cluster_addons = {
    vpc-cni = {
      most_recent = true
    }
    coredns = {
      most_recent = true
    }
    kube-proxy = {
      most_recent = true
    }
  }

  eks_managed_node_groups = {
    default = {
      name           = "dryrun-eks-default"
      instance_types = [var.node_instance_type]

      min_size     = var.node_group_min_size
      desired_size = var.node_group_desired_size
      max_size     = var.node_group_max_size

      subnet_ids = local.private_subnet_ids
    }
  }

  # Quem executa o apply recebe acesso de administrador ao cluster
  enable_cluster_creator_admin_permissions = true
}

# Libera os nodes do EKS a acessar o cluster MSK (TLS 9094 e IAM 9098)
resource "aws_vpc_security_group_ingress_rule" "eks_nodes_to_msk_tls" {
  security_group_id            = local.msk_security_group_id
  referenced_security_group_id = module.eks.node_security_group_id
  ip_protocol                  = "tcp"
  from_port                    = 9094
  to_port                      = 9094
  description                  = "EKS node group -> MSK (TLS)"
}

resource "aws_vpc_security_group_ingress_rule" "eks_nodes_to_msk_iam" {
  security_group_id            = local.msk_security_group_id
  referenced_security_group_id = module.eks.node_security_group_id
  ip_protocol                  = "tcp"
  from_port                    = 9098
  to_port                      = 9098
  description                  = "EKS node group -> MSK (SASL/IAM)"
}
