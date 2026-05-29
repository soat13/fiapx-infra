locals {
  dlq_queues         = { for k, v in var.queues : k => v if v.create_dlq }
  queues_with_policy = { for k, v in var.queues : k => v if length(v.allowed_sns_source_arns) > 0 || length(v.allowed_s3_source_arns) > 0 }

  queue_names = { for k, v in var.queues : k => v.fifo_queue ? "${k}.fifo" : k }
  dlq_names   = { for k, v in var.queues : k => v.fifo_queue ? "${k}-dlq.fifo" : "${k}-dlq" }

  deduplication_scope = {
    for k, v in var.queues : k => v.deduplication_scope != null ? v.deduplication_scope : (v.fifo_queue ? "messageGroup" : null)
  }
  fifo_throughput_limit = {
    for k, v in var.queues : k => v.fifo_throughput_limit != null ? v.fifo_throughput_limit : (v.fifo_queue ? "perMessageGroupId" : null)
  }
}
