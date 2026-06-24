terraform {
  source = "${get_terragrunt_dir()}/../../../modules//sns"
}

locals {
  env_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  tags     = local.env_vars.locals.tags
}

dependency "sqs" {
  config_path = "../sqs"

  mock_outputs = {
    queue_arns = {
      "process-status-changed" = "arn:aws:sqs:us-east-1:000000000000:process-status-changed.fifo"
      "process-failed"         = "arn:aws:sqs:us-east-1:000000000000:process-failed"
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
  topics = {
    "process-status-changed" = {
      fifo_topic        = true
      kms_master_key_id = dependency.kms.outputs.key_arn
      subscriptions = {
        "process-status-changed" = {
          endpoint = dependency.sqs.outputs.queue_arns["process-status-changed"]
        }
        "process-failed" = {
          endpoint            = dependency.sqs.outputs.queue_arns["process-failed"]
          filter_policy       = jsonencode({ status = ["failed"] })
          filter_policy_scope = "MessageBody"
        }
      }
    }
  }

  tags = local.tags
}
