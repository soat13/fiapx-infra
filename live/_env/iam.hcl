terraform {
  source = "${get_terragrunt_dir()}/../../../modules//iam"
}

locals {
  env_vars     = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  cluster_name = local.env_vars.locals.cluster_name
  tags         = local.env_vars.locals.tags
}

inputs = {
  attach_policies = false
  create_policies = false

  cluster_name              = local.cluster_name
  aws_region                = "us-east-1"
  existing_cluster_role_arn = "arn:aws:iam::${get_aws_account_id()}:role/LabRole"
  existing_node_role_arn    = "arn:aws:iam::${get_aws_account_id()}:role/LabRole"

  tags = local.tags
}
