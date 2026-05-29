resource "aws_sqs_queue" "this" {
  for_each = var.queues

  name = local.queue_names[each.key]

  fifo_queue                  = each.value.fifo_queue
  content_based_deduplication = each.value.fifo_queue

  delay_seconds              = each.value.delay_seconds
  max_message_size           = each.value.max_message_size
  message_retention_seconds  = each.value.message_retention_seconds
  receive_wait_time_seconds  = each.value.receive_wait_time_seconds
  visibility_timeout_seconds = each.value.visibility_timeout_seconds

  deduplication_scope   = local.deduplication_scope[each.key]
  fifo_throughput_limit = local.fifo_throughput_limit[each.key]

  kms_master_key_id                 = each.value.kms_master_key_id
  kms_data_key_reuse_period_seconds = each.value.kms_master_key_id != null ? 300 : null

  redrive_policy = each.value.create_dlq ? jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dlq[each.key].arn
    maxReceiveCount     = each.value.max_receive_count
  }) : null

  tags = merge(var.tags, {
    Name = local.queue_names[each.key]
  })
}

resource "aws_sqs_queue" "dlq" {
  for_each = local.dlq_queues

  name = local.dlq_names[each.key]

  fifo_queue                = each.value.fifo_queue
  message_retention_seconds = 1209600 # 14 days

  kms_master_key_id                 = each.value.kms_master_key_id
  kms_data_key_reuse_period_seconds = each.value.kms_master_key_id != null ? 300 : null

  tags = merge(var.tags, {
    Name = local.dlq_names[each.key]
  })
}

moved {
  from = aws_sqs_queue_policy.allow_sns
  to   = aws_sqs_queue_policy.allow_sources
}

resource "aws_sqs_queue_policy" "allow_sources" {
  for_each = local.queues_with_policy

  queue_url = aws_sqs_queue.this[each.key].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat(
      length(each.value.allowed_sns_source_arns) > 0 ? [
        {
          Sid       = "AllowSNS"
          Effect    = "Allow"
          Principal = { Service = "sns.amazonaws.com" }
          Action    = "sqs:SendMessage"
          Resource  = aws_sqs_queue.this[each.key].arn
          Condition = {
            ArnEquals = { "aws:SourceArn" = each.value.allowed_sns_source_arns }
          }
        }
      ] : [],
      length(each.value.allowed_s3_source_arns) > 0 ? [
        {
          Sid       = "AllowS3"
          Effect    = "Allow"
          Principal = { Service = "s3.amazonaws.com" }
          Action    = "sqs:SendMessage"
          Resource  = aws_sqs_queue.this[each.key].arn
          Condition = {
            ArnEquals = { "aws:SourceArn" = each.value.allowed_s3_source_arns }
          }
        }
      ] : []
    )
  })
}
