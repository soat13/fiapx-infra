locals {
  env              = "prod"
  cluster_name     = "fiapx-eks-prod"
  node_min_size    = 2
  node_max_size    = 6
  s3_force_destroy = false
  frontend_origins = ["https://app.fiapx.example.com"]
  tags = {
    Environment = "prod"
    ManagedBy   = "terragrunt"
    Project     = "fiapx"
  }
}
