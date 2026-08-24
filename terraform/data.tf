# Estado remoto do dryrun-infra-core: VPC e subnets privadas
data "terraform_remote_state" "core" {
  backend = "s3"

  config = {
    bucket = var.state_bucket
    key    = "dryrun-infra-core/terraform.tfstate"
    region = var.aws_region
  }
}

# Estado remoto do dryrun-infra-msk: security group do cluster MSK
data "terraform_remote_state" "msk" {
  backend = "s3"

  config = {
    bucket = var.state_bucket
    key    = "dryrun-infra-msk/terraform.tfstate"
    region = var.aws_region
  }
}

locals {
  vpc_id                = data.terraform_remote_state.core.outputs.vpc_id
  private_subnet_ids    = data.terraform_remote_state.core.outputs.private_subnet_ids
  msk_security_group_id = data.terraform_remote_state.msk.outputs.cluster_security_group_id
}
