include "root" {
  path = find_in_parent_folders("root.hcl")
}

include "env" {
  path   = "${get_terragrunt_dir()}/../../_env/s3.hcl"
  expose = true
}

locals {
  env = read_terragrunt_config(find_in_parent_folders("env.hcl")).locals.env
}

inputs = {
  bucket_name               = "fiapx-output-${local.env}"
  lifecycle_expiration_days = 7
}
