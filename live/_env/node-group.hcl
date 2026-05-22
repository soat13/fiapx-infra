terraform {
  source = "${get_terragrunt_dir()}/../../../modules//node-group"
}

inputs = {
  instance_types  = ["t3.medium"]
  ami_type        = "AL2023_x86_64_STANDARD"
  capacity_type   = "ON_DEMAND"
  disk_size       = 20
  max_unavailable = 1
  imds_hop_limit  = 10
}
