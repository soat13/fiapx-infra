locals {
  topic_names = { for k, v in var.topics : k => v.fifo_topic ? "${k}.fifo" : k }

  all_subscriptions = merge([
    for topic_key, topic in var.topics : {
      for sub_key, sub in topic.subscriptions :
      "${topic_key}/${sub_key}" => merge(sub, { topic_key = topic_key })
    }
  ]...)
}
