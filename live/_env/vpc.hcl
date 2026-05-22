terraform {
  source = "${get_terragrunt_dir()}/../../../modules//vpc"
}

inputs = {
  vpc_cidr                 = "10.0.0.0/16"
  availability_zones_count = 2
}
