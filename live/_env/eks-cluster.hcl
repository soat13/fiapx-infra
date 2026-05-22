terraform {
  source = "${get_terragrunt_dir()}/../../../modules//eks-cluster"
}

inputs = {
  kubernetes_version           = "1.30"
  endpoint_public_access       = true
  endpoint_public_access_cidrs = ["0.0.0.0/0"]
  enabled_cluster_log_types    = ["api", "audit", "authenticator", "controllerManager", "scheduler"]
  log_retention_days           = 7
}
