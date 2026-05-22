include "root" {
  path = find_in_parent_folders("root.hcl")
}

include "env" {
  path   = "${get_terragrunt_dir()}/../../_env/dynamodb.hcl"
  expose = true
}

inputs = {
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

  tags = {
    Environment = "prod"
    ManagedBy   = "terragrunt"
    Project     = "fiapx"
  }
}
