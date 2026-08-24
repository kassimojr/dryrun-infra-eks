provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project   = "dryrun"
      ManagedBy = "terraform"
      Repo      = "dryrun-infra-eks"
    }
  }
}
