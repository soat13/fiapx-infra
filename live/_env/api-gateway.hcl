terraform {
  source = "${get_terragrunt_dir()}/../../../modules//api-gateway"
}

locals {
  env_vars     = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  env          = local.env_vars.locals.env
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

dependency "lambda_authorizer" {
  config_path = "../lambda-authorizer"

  mock_outputs = {
    lambda_invoke_arn = "arn:aws:apigateway:us-east-1:lambda:path/2015-03-31/functions/arn:aws:lambda:us-east-1:000000000000:function:mock/invocations"
  }

  mock_outputs_merge_strategy_with_state  = "shallow"
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

inputs = {
  name                   = "${local.cluster_name}-api"
  stage_name             = local.env
  load_balancer_uri      = dependency.alb.outputs.dns_name
  service_token          = dependency.alb.outputs.service_token
  auth_lambda_invoke_arn = dependency.lambda_authorizer.outputs.lambda_invoke_arn

  tags = local.tags
}
