terraform {
  source = "${get_terragrunt_dir()}/../../../modules//s3-website"
}

locals {
  env_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  env      = local.env_vars.locals.env
  tags     = local.env_vars.locals.tags
}

inputs = {
  bucket_name   = "fiapx-${local.env}-web"
  force_destroy = local.env_vars.locals.s3_force_destroy

  tags = local.tags
}
