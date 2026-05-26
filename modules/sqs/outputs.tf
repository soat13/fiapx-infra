output "queue_arns" {
  description = "Map of queue key to ARN"
  value       = { for k, q in aws_sqs_queue.this : k => q.arn }
}

output "queue_urls" {
  description = "Map of queue key to URL"
  value       = { for k, q in aws_sqs_queue.this : k => q.id }
}

output "queue_names" {
  description = "Map of queue key to actual queue name"
  value       = { for k, q in aws_sqs_queue.this : k => q.name }
}

output "dlq_arns" {
  description = "Map of queue key to DLQ ARN (only queues with create_dlq=true)"
  value       = { for k, q in aws_sqs_queue.dlq : k => q.arn }
}
