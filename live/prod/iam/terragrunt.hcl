include "root" {
  path = find_in_parent_folders("root.hcl")
}

include "env" {
  path   = "${get_terragrunt_dir()}/../../_env/iam.hcl"
  expose = true
}

inputs = {
  cluster_name              = "fiapx-eks-prod"
  aws_region                = "us-east-1"
  existing_cluster_role_arn = "arn:aws:iam::409721164017:role/LabRole"
  existing_node_role_arn    = "arn:aws:iam::409721164017:role/LabRole"

  tags = {
    Environment = "prod"
    ManagedBy   = "terragrunt"
    Project     = "fiapx"
  }
}
