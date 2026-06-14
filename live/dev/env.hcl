locals {
  env              = "dev"
  cluster_name     = "fiapx-eks-dev"
  node_min_size    = 1
  node_max_size    = 4
  s3_force_destroy = true
  frontend_origins = ["*"]
  tags = {
    Environment = "dev"
    ManagedBy   = "terragrunt"
    Project     = "fiapx"
  }
}
