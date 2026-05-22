include "root" {
  path = find_in_parent_folders("root.hcl")
}

include "env" {
  path   = "${get_terragrunt_dir()}/../../_env/node-group.hcl"
  expose = true
}

dependency "eks_cluster" {
  config_path = "../eks-cluster"

  mock_outputs = {
    node_security_group_id = "sg-mock"
  }

  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

dependency "iam" {
  config_path = "../iam"

  mock_outputs = {
    eks_node_role_arn = "arn:aws:iam::000000000000:role/MockRole"
  }

  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

dependency "vpc" {
  config_path = "../vpc"

  mock_outputs = {
    private_subnet_ids = ["subnet-mock-1", "subnet-mock-2"]
  }

  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

inputs = {
  cluster_name           = "fiapx-eks-prod"
  node_group_name        = "fiapx-eks-prod-node-group"
  node_role_arn          = dependency.iam.outputs.eks_node_role_arn
  subnet_ids             = dependency.vpc.outputs.private_subnet_ids
  node_security_group_id = dependency.eks_cluster.outputs.node_security_group_id
  desired_size           = 2
  max_size               = 6
  min_size               = 2

  labels = {
    Environment = "prod"
    ManagedBy   = "terraform"
    Workload    = "general"
  }

  tags = {
    Environment = "prod"
    ManagedBy   = "terragrunt"
    Project     = "fiapx"
  }
}
