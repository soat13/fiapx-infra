variable "topics" {
  description = "Map of SNS topics to create"
  type = map(object({
    fifo_topic        = optional(bool, false)
    kms_master_key_id = optional(string, null)
    delivery_policy   = optional(string, null)
    topic_policy      = optional(string, null)
    subscriptions = optional(map(object({
      endpoint             = string
      raw_message_delivery = optional(bool, true)
      filter_policy        = optional(string, null)
      filter_policy_scope  = optional(string, null)
    })), {})
  }))
  default = {}
}

variable "tags" {
  description = "A map of tags to assign to all resources"
  type        = map(string)
  default     = {}
}
