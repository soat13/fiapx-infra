output "arns" {
  description = "Map of table name to ARN"
  value       = { for k, v in aws_dynamodb_table.this : k => v.arn }
}

output "ids" {
  description = "Map of table name to ID"
  value       = { for k, v in aws_dynamodb_table.this : k => v.id }
}
