variable "queues" {
  description = "Map of SQS queues to create"
  type = map(object({
    fifo_queue                 = optional(bool, false)
    delay_seconds              = optional(number, 0)
    max_message_size           = optional(number, 262144)
    message_retention_seconds  = optional(number, 345600)
    receive_wait_time_seconds  = optional(number, 0)
    visibility_timeout_seconds = optional(number, 30)
    kms_master_key_id          = optional(string, null)
    create_dlq                 = optional(bool, true)
    max_receive_count          = optional(number, 5)
    deduplication_scope        = optional(string, null)
    fifo_throughput_limit      = optional(string, null)
    allowed_sns_source_arns    = optional(list(string), [])
    allowed_s3_source_arns     = optional(list(string), [])
  }))
  default = {}
}

variable "tags" {
  description = "A map of tags to assign to all resources"
  type        = map(string)
  default     = {}
}
