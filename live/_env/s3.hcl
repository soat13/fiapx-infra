terraform {
  source = "${get_terragrunt_dir()}/../../../modules//s3"
}

inputs = {
  enable_versioning = false
}
