terraform {
  source = "${get_terragrunt_dir()}/../../../modules//node-group"
}

locals {
  env_vars     = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  env          = local.env_vars.locals.env
  cluster_name = local.env_vars.locals.cluster_name
  tags         = local.env_vars.locals.tags
}

dependency "eks_cluster" {
  config_path = "../eks-cluster"

  mock_outputs = {
    node_security_group_id = "sg-mock"
  }

  mock_outputs_merge_strategy_with_state  = "shallow"
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

dependency "iam" {
  config_path = "../iam"

  mock_outputs = {
    eks_node_role_arn = "arn:aws:iam::000000000000:role/MockRole"
  }

  mock_outputs_merge_strategy_with_state  = "shallow"
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

dependency "vpc" {
  config_path = "../vpc"

  mock_outputs = {
    private_subnet_ids = ["subnet-mock-1", "subnet-mock-2"]
  }

  mock_outputs_merge_strategy_with_state  = "shallow"
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

inputs = {
  instance_types  = ["t3.medium"]
  ami_type        = "AL2023_x86_64_STANDARD"
  capacity_type   = "SPOT"
  disk_size       = 20
  max_unavailable = 1
  imds_hop_limit  = 10

  cluster_name           = local.cluster_name
  node_group_name        = "${local.cluster_name}-node-group"
  node_role_arn          = dependency.iam.outputs.eks_node_role_arn
  subnet_ids             = dependency.vpc.outputs.private_subnet_ids
  node_security_group_id = dependency.eks_cluster.outputs.node_security_group_id
  desired_size           = 1
  max_size               = local.env_vars.locals.node_max_size
  min_size               = local.env_vars.locals.node_min_size

  labels = {
    Environment = local.env
    ManagedBy   = "terragrunt"
    Workload    = "general"
  }

  tags = local.tags
}
