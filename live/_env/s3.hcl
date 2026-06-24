terraform {
  source = "${get_terragrunt_dir()}/../../../modules//s3"
}

locals {
  env_vars         = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  env              = local.env_vars.locals.env
  tags             = local.env_vars.locals.tags
  frontend_origins = local.env_vars.locals.frontend_origins
}

dependency "sqs" {
  config_path = "../sqs"

  mock_outputs = {
    queue_arns = {
      "video-uploaded" = "arn:aws:sqs:us-east-1:000000000000:video-uploaded"
    }
  }

  mock_outputs_merge_strategy_with_state  = "shallow"
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

dependency "kms" {
  config_path = "../kms"

  mock_outputs = {
    key_arn = "arn:aws:kms:us-east-1:000000000000:key/mock-key-id"
  }

  mock_outputs_merge_strategy_with_state  = "shallow"
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
}

inputs = {
  bucket_name   = "fiapx-${local.env}-any"
  force_destroy = local.env_vars.locals.s3_force_destroy
  kms_key_arn   = dependency.kms.outputs.key_arn

  folder_prefixes = ["users/"]

  notification_filter_prefix   = "users/"
  notification_sqs_arn         = dependency.sqs.outputs.queue_arns["video-uploaded"]
  notification_filter_suffixes = [".mp4", ".avi", ".mov", ".mkv", ".wmv", ".flv", ".webm"]

  cors_allowed_origins = local.frontend_origins

  tags = local.tags
}
