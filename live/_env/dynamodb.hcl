terraform {
  source = "${get_terragrunt_dir()}/../../../modules//dynamodb"
}

locals {
  env_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  tags     = local.env_vars.locals.tags
}

inputs = {
  billing_mode = "PAY_PER_REQUEST"

  name     = "users"
  hash_key = "email"

  attributes = [
    { name = "email", type = "S" },
    { name = "user_id", type = "S" }
  ]

  global_secondary_indexes = [
    {
      name            = "user_id-index"
      hash_key        = "user_id"
      projection_type = "ALL"
    }
  ]

  tags = local.tags
}
