terraform {
  source = "${get_terragrunt_dir()}/../../../modules//dynamodb"
}

inputs = {
  billing_mode = "PAY_PER_REQUEST"
}
