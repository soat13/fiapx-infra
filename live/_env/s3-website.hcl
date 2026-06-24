terraform {
  source = "${get_terragrunt_dir()}/../../../modules//s3-website"
}

locals {
  env_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  env      = local.env_vars.locals.env
  tags     = local.env_vars.locals.tags
}

dependency "api_gateway" {
  config_path = "../api-gateway"

  mock_outputs = {
    invoke_url = "https://mock-api-id.execute-api.us-east-1.amazonaws.com/${local.env}"
  }

  mock_outputs_merge_strategy_with_state  = "shallow"
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

inputs = {
  bucket_name   = "fiapx-${local.env}-web"
  force_destroy = local.env_vars.locals.s3_force_destroy

  # Single API Gateway fronts both /users/* and /videos/*, so both bases are the same invoke URL.
  auth_base_url = dependency.api_gateway.outputs.invoke_url
  api_base_url  = dependency.api_gateway.outputs.invoke_url

  tags = local.tags
}
