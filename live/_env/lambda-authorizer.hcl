terraform {
  source = "${get_terragrunt_dir()}/../../../modules//lambda-authorizer"
}

locals {
  env_vars     = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  cluster_name = local.env_vars.locals.cluster_name
  tags         = local.env_vars.locals.tags
}

dependency "alb" {
  config_path = "../alb"

  mock_outputs = {
    dns_name      = "http://mock-alb.elb.amazonaws.com"
    service_token = "mock-service-token"
  }

  mock_outputs_merge_strategy_with_state  = "shallow"
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

inputs = {
  lambda_zip_path = "${get_terragrunt_dir()}/../../../bin/authorizer.zip"
  lambda_role_arn = "arn:aws:iam::${get_aws_account_id()}:role/LabRole"

  name = "${local.cluster_name}-authorizer"

  env_vars = {
    AUTH_API_URL  = "${dependency.alb.outputs.dns_name}/users/validate"
    SERVICE_TOKEN = dependency.alb.outputs.service_token
  }

  tags = local.tags
}
