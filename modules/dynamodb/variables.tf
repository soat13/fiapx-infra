variable "billing_mode" {
  description = "Default billing mode applied to all tables"
  type        = string
  default     = "PAY_PER_REQUEST"
}

variable "tables" {
  description = "Map of DynamoDB table configurations, keyed by table name"
  type = map(object({
    hash_key     = string
    range_key    = optional(string)
    billing_mode = optional(string)
    attributes = list(object({
      name = string
      type = string
    }))
    global_secondary_indexes = optional(list(object({
      name               = string
      hash_key           = string
      range_key          = optional(string)
      projection_type    = string
      non_key_attributes = optional(list(string))
      read_capacity      = optional(number)
      write_capacity     = optional(number)
    })), [])
  }))
}

variable "tags" {
  description = "Tags applied to all tables"
  type        = map(string)
  default     = {}
}
