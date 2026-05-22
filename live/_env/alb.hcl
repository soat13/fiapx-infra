terraform {
  source = "${get_terragrunt_dir()}/../../../modules//alb"
}

inputs = {
  node_port      = 30007
  auth_node_port = 30008
}
