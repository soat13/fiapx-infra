include "root" {
  path = find_in_parent_folders("root.hcl")
}

include "env" {
  path   = "${get_terragrunt_dir()}/../../_env/kms.hcl"
  expose = true
}

inputs = {
  name       = "fiapx-eks-dev-kms-key"
  alias_name = "fiapx-eks-dev"

  tags = {
    Environment = "dev"
    ManagedBy   = "terragrunt"
    Project     = "fiapx"
  }
}
