terraform {
  source = "${get_terragrunt_dir()}/../../../modules//sqs"
}

locals {
  env_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  tags     = local.env_vars.locals.tags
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
  queues = {
    "video-uploaded" = {
      kms_master_key_id      = dependency.kms.outputs.key_arn
      allowed_s3_source_arns = ["arn:aws:s3:::fiapx-${local.env_vars.locals.env}-any"]
    }
    "process-failed" = {
      kms_master_key_id       = dependency.kms.outputs.key_arn
      allowed_sns_source_arns = ["arn:aws:sns:us-east-1:${get_aws_account_id()}:process-status-changed.fifo"]
    }
    "process-status-changed" = {
      fifo_queue              = true
      create_dlq              = false
      kms_master_key_id       = dependency.kms.outputs.key_arn
      allowed_sns_source_arns = ["arn:aws:sns:us-east-1:${get_aws_account_id()}:process-status-changed.fifo"]
    }
  }

  tags = local.tags
}
