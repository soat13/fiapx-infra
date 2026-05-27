terraform {
  source = "${get_terragrunt_dir()}/../../../modules//s3"
}

locals {
  env_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  tags     = local.env_vars.locals.tags
}

inputs = {
  enable_versioning = false
  force_destroy     = local.env_vars.locals.s3_force_destroy

  tags = local.tags
}
