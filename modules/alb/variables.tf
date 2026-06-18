variable "project_name" {
  description = "Project name"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public Subnet IDs for ALB"
  type        = list(string)
}

variable "tags" {
  description = "Tags"
  type        = map(string)
  default     = {}
}

variable "node_port" {
  description = "The NodePort the main application is listening on"
  type        = number
  default     = 30007
}

variable "auth_node_port" {
  description = "The NodePort the auth application is listening on"
  type        = number
  default     = 30008
}

variable "autoscaling_group_names" {
  description = "List of AutoScaling Group names to attach to ALB target groups"
  type        = list(string)
  default     = []
}

variable "node_security_group_id" {
  description = "EKS node security group ID. The ALB is granted ingress to the service NodePorts on this SG so nodes are reachable only through the ALB."
  type        = string
}
