terraform {
  required_version = ">= 1.7"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    # bucket = "dryrun-terraform-state-<account_id>" (informado via -backend-config)
    key            = "dryrun-infra-eks/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "dryrun-terraform-lock"
    encrypt        = true
  }
}
