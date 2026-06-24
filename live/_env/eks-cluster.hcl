terraform {
  source = "${get_terragrunt_dir()}/../../../modules//eks-cluster"
}

locals {
  env_vars     = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  cluster_name = local.env_vars.locals.cluster_name
  tags         = local.env_vars.locals.tags
}

dependency "vpc" {
  config_path = "../vpc"

  mock_outputs = {
    vpc_id             = "vpc-mock"
    vpc_cidr           = "10.0.0.0/16"
    private_subnet_ids = ["subnet-mock-1", "subnet-mock-2"]
  }

  mock_outputs_merge_strategy_with_state  = "shallow"
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

dependency "kms" {
  config_path = "../kms"

  mock_outputs = {
    key_arn = "arn:aws:kms:us-east-1:000000000000:key/mock-key-id"
  }

  mock_outputs_merge_strategy_with_state  = "shallow"
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

dependency "iam" {
  config_path = "../iam"

  mock_outputs = {
    eks_cluster_role_arn = "arn:aws:iam::000000000000:role/MockRole"
  }

  mock_outputs_merge_strategy_with_state  = "shallow"
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

inputs = {
  kubernetes_version           = "1.35"
  endpoint_public_access       = true
  endpoint_public_access_cidrs = ["0.0.0.0/0"]
  enabled_cluster_log_types    = ["api", "audit", "authenticator", "controllerManager", "scheduler"]
  log_retention_days           = 7

  cluster_name       = local.cluster_name
  cluster_role_arn   = dependency.iam.outputs.eks_cluster_role_arn
  vpc_id             = dependency.vpc.outputs.vpc_id
  vpc_cidr           = dependency.vpc.outputs.vpc_cidr
  private_subnet_ids = dependency.vpc.outputs.private_subnet_ids
  kms_key_arn        = dependency.kms.outputs.key_arn

  tags = local.tags
}
