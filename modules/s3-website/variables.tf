variable "bucket_name" {
  description = "Name of the S3 bucket that hosts the static website"
  type        = string
}

variable "force_destroy" {
  description = "Allow bucket to be destroyed even if it contains objects"
  type        = bool
  default     = false
}

variable "index_document" {
  description = "Object key served at the website root"
  type        = string
  default     = "index.html"
}

variable "error_document" {
  description = "Object key returned for 4XX errors"
  type        = string
  default     = "index.html"
}

variable "auth_base_url" {
  description = "Public base URL for the auth API (injected into runtime-config.js)"
  type        = string
}

variable "api_base_url" {
  description = "Public base URL for the video API (injected into runtime-config.js)"
  type        = string
}

variable "tags" {
  description = "A map of tags to assign to the resource"
  type        = map(string)
  default     = {}
}
