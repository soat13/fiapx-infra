terraform {
  source = "${get_terragrunt_dir()}/../../../modules//vpc"
}

locals {
  env_vars     = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  cluster_name = local.env_vars.locals.cluster_name
  tags         = local.env_vars.locals.tags
}

inputs = {
  vpc_cidr                 = "10.0.0.0/16"
  availability_zones_count = 2

  name         = local.cluster_name
  cluster_name = local.cluster_name

  tags = local.tags
}
