terraform {
  source = "${get_terragrunt_dir()}/../../../modules//iam"
}

inputs = {
  attach_policies = false
  create_policies = false
}
