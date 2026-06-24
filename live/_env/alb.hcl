terraform {
  source = "${get_terragrunt_dir()}/../../../modules//alb"
}

locals {
  env_vars     = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  cluster_name = local.env_vars.locals.cluster_name
  tags         = local.env_vars.locals.tags
}

dependency "vpc" {
  config_path = "../vpc"

  mock_outputs = {
    vpc_id            = "vpc-mock"
    public_subnet_ids = ["subnet-mock-1", "subnet-mock-2"]
  }

  mock_outputs_merge_strategy_with_state  = "shallow"
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

dependency "node_group" {
  config_path = "../node-group"

  mock_outputs = {
    autoscaling_group_names = ["mock-asg"]
  }

  mock_outputs_merge_strategy_with_state  = "shallow"
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

dependency "eks_cluster" {
  config_path = "../eks-cluster"

  mock_outputs = {
    node_security_group_id = "sg-mock-node"
  }

  mock_outputs_merge_strategy_with_state  = "shallow"
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

inputs = {
  node_port      = 30007
  auth_node_port = 30008

  project_name            = local.cluster_name
  vpc_id                  = dependency.vpc.outputs.vpc_id
  public_subnet_ids       = dependency.vpc.outputs.public_subnet_ids
  autoscaling_group_names = dependency.node_group.outputs.autoscaling_group_names
  node_security_group_id  = dependency.eks_cluster.outputs.node_security_group_id

  tags = local.tags
}
