output "topic_arns" {
  description = "Map of topic key to ARN"
  value       = { for k, t in aws_sns_topic.this : k => t.arn }
}

output "topic_names" {
  description = "Map of topic key to actual topic name"
  value       = { for k, t in aws_sns_topic.this : k => t.name }
}

output "topic_arn_bases" {
  description = "Map of topic key to ARN prefix (ARN without the topic name suffix)"
  value       = { for k, t in aws_sns_topic.this : k => trimsuffix(t.arn, ":${t.name}") }
}
