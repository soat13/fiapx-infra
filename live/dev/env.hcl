locals {
  env              = "dev"
  cluster_name     = "fiapx-eks-dev"
  node_min_size    = 0
  node_max_size    = 2
  s3_force_destroy = true
  frontend_origins = ["*"]
  tags = {
    Environment = "dev"
    ManagedBy   = "terragrunt"
    Project     = "fiapx"
  }
}
