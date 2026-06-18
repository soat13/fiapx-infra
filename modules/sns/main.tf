resource "aws_sns_topic" "this" {
  for_each = var.topics

  name = local.topic_names[each.key]

  fifo_topic                  = each.value.fifo_topic
  content_based_deduplication = each.value.fifo_topic

  kms_master_key_id = each.value.kms_master_key_id
  delivery_policy   = each.value.delivery_policy

  tags = merge(var.tags, {
    Name = local.topic_names[each.key]
  })
}

resource "aws_sns_topic_policy" "this" {
  for_each = { for k, v in var.topics : k => v if v.topic_policy != null }

  arn    = aws_sns_topic.this[each.key].arn
  policy = each.value.topic_policy
}

resource "aws_sns_topic_subscription" "this" {
  for_each = local.all_subscriptions

  protocol  = "sqs"
  topic_arn = aws_sns_topic.this[each.value.topic_key].arn
  endpoint  = each.value.endpoint

  raw_message_delivery = each.value.raw_message_delivery
  filter_policy        = each.value.filter_policy
  filter_policy_scope  = each.value.filter_policy_scope
}
