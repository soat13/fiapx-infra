include "root" {
  path = find_in_parent_folders("root.hcl")
}

include "env" {
  path   = "${get_terragrunt_dir()}/../../_env/s3.hcl"
  expose = true
}

inputs = {
  bucket_name               = "fiapx-output-prod"
  lifecycle_expiration_days = 7
  force_destroy             = false

  tags = {
    Environment = "prod"
    ManagedBy   = "terragrunt"
    Project     = "fiapx"
  }
}
