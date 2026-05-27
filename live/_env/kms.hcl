terraform {
  source = "${get_terragrunt_dir()}/../../../modules//kms"
}

locals {
  env_vars     = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  cluster_name = local.env_vars.locals.cluster_name
  tags         = local.env_vars.locals.tags
}

inputs = {
  description     = "KMS key for fiapx encryption (EKS, SQS, S3)"
  deletion_window = 30

  name       = "${local.cluster_name}-kms-key"
  alias_name = local.cluster_name

  tags = local.tags
}
