variable "bucket_name" {
  description = "Name of the S3 bucket"
  type        = string
}

variable "kms_key_arn" {
  description = "KMS key ARN for server-side encryption"
  type        = string
  default     = null
}

variable "force_destroy" {
  description = "Allow bucket to be destroyed even if it contains objects"
  type        = bool
  default     = false
}

variable "tags" {
  description = "A map of tags to assign to the resource"
  type        = map(string)
  default     = {}
}

variable "notification_sqs_arn" {
  description = "SQS queue ARN to receive S3 event notifications"
  type        = string
  default     = null
}

variable "notification_filter_prefix" {
  description = "Object key prefix filter for S3 event notifications"
  type        = string
  default     = null
}

variable "folder_prefixes" {
  description = "Zero-byte placeholder objects to create (e.g. [\"users/\"]) so the prefix exists in console before any data is written"
  type        = list(string)
  default     = []
}

variable "notification_filter_suffixes" {
  description = "Object key suffix filters for S3 event notifications — one queue entry per suffix. Use to restrict events to specific file extensions (e.g. [\".mp4\", \".avi\"]) so processor outputs do not re-trigger the queue."
  type        = list(string)
  default     = []
}

variable "cors_allowed_origins" {
  description = "Browser origins allowed to PUT/GET objects via presigned URLs (CORS). Empty list disables the CORS configuration."
  type        = list(string)
  default     = []
}
