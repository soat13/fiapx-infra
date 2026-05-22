include "root" {
  path = find_in_parent_folders("root.hcl")
}

include "env" {
  path   = "${get_terragrunt_dir()}/../../_env/vpc.hcl"
  expose = true
}

inputs = {
  name         = "fiapx-eks-dev"
  cluster_name = "fiapx-eks-dev"

  tags = {
    Environment = "dev"
    ManagedBy   = "terragrunt"
    Project     = "fiapx"
  }
}
