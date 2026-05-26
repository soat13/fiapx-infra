include "root" {
  path = find_in_parent_folders("root.hcl")
}

include "env" {
  path   = "${get_terragrunt_dir()}/../../_env/sqs.hcl"
  expose = true
}

dependency "kms" {
  config_path = "../kms"

  mock_outputs = {
    key_arn = "arn:aws:kms:us-east-1:000000000000:key/mock-key-id"
  }

  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

inputs = {
  queues = {
    "video-uploaded" = {
      create_dlq        = true
      kms_master_key_id = dependency.kms.outputs.key_arn
    }
    "process-failed" = {
      create_dlq        = true
      kms_master_key_id = dependency.kms.outputs.key_arn
    }
    "process-status-changed" = {
      fifo_queue              = true
      kms_master_key_id       = dependency.kms.outputs.key_arn
      allowed_sns_source_arns = ["arn:aws:sns:us-east-1:${get_aws_account_id()}:process-status-changed.fifo"]
    }
  }

  tags = {
    Environment = "prod"
    ManagedBy   = "terragrunt"
    Project     = "fiapx"
  }
}
