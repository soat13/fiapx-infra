include "root" {
  path = find_in_parent_folders("root.hcl")
}

include "env" {
  path   = "${get_terragrunt_dir()}/../../_env/sns.hcl"
  expose = true
}

dependency "sqs" {
  config_path = "../sqs"

  mock_outputs = {
    queue_arns = {
      "process-status-changed" = "arn:aws:sqs:us-east-1:000000000000:process-status-changed.fifo"
    }
  }

  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

dependency "kms" {
  config_path = "../kms"

  mock_outputs = {
    key_arn = "arn:aws:kms:us-east-1:000000000000:key/mock-key-id"
  }

  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

inputs = {
  topics = {
    "process-status-changed" = {
      fifo_topic        = true
      kms_master_key_id = dependency.kms.outputs.key_arn
      subscriptions = {
        "process-status-changed" = {
          endpoint = dependency.sqs.outputs.queue_arns["process-status-changed"]
        }
      }
    }
  }

  tags = {
    Environment = "prod"
    ManagedBy   = "terragrunt"
    Project     = "fiapx"
  }
}
