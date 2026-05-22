include "root" {
  path = find_in_parent_folders("root.hcl")
}

include "env" {
  path   = "${get_terragrunt_dir()}/../../_env/vpc.hcl"
  expose = true
}

inputs = {
  name         = "fiapx-eks-prod"
  cluster_name = "fiapx-eks-prod"

  tags = {
    Environment = "prod"
    ManagedBy   = "terragrunt"
    Project     = "fiapx"
  }
}
