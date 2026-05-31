terraform {
  source = "${get_terragrunt_dir()}/../../../modules//dynamodb"
}

locals {
  env_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  tags     = local.env_vars.locals.tags
}

inputs = {
  tables = {
    "users" = {
      hash_key = "id"
      attributes = [
        { name = "id", type = "S" },
        { name = "email", type = "S" }
      ]
      global_secondary_indexes = [
        {
          name            = "email-index"
          hash_key        = "email"
          projection_type = "ALL"
        }
      ]
    }
    "videos" = {
      hash_key = "id"
      attributes = [
        { name = "id", type = "S" },
        { name = "user_id", type = "S" }
      ]
      global_secondary_indexes = [
        {
          name            = "user_id-index"
          hash_key        = "user_id"
          projection_type = "ALL"
        }
      ]
    }
  }

  tags = local.tags
}
