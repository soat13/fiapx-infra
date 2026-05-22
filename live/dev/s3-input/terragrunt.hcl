include "root" {
  path = find_in_parent_folders("root.hcl")
}

include "env" {
  path   = "${get_terragrunt_dir()}/../../_env/s3.hcl"
  expose = true
}

inputs = {
  bucket_name               = "fiapx-input-dev"
  lifecycle_expiration_days = 1
  force_destroy             = true

  tags = {
    Environment = "dev"
    ManagedBy   = "terragrunt"
    Project     = "fiapx"
  }
}
