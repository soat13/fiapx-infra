include "root" {
  path = find_in_parent_folders("root.hcl")
}

include "env" {
  path   = "${get_terragrunt_dir()}/../../_env/alb.hcl"
  expose = true
}

dependency "vpc" {
  config_path = "../vpc"

  mock_outputs = {
    vpc_id            = "vpc-mock"
    public_subnet_ids = ["subnet-mock-1", "subnet-mock-2"]
  }

  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

dependency "node_group" {
  config_path = "../node-group"

  mock_outputs = {
    autoscaling_group_names = ["mock-asg"]
  }

  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

inputs = {
  project_name            = "fiapx-eks-prod"
  vpc_id                  = dependency.vpc.outputs.vpc_id
  public_subnet_ids       = dependency.vpc.outputs.public_subnet_ids
  autoscaling_group_names = dependency.node_group.outputs.autoscaling_group_names
  service_token           = "placeholder-replace-with-api-gateway"

  tags = {
    Environment = "prod"
    ManagedBy   = "terragrunt"
    Project     = "fiapx"
  }
}
