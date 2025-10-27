variable "function_name" {
  description = "Name of the Lambda function"
  type        = string
}

variable "handler" {
  description = "Lambda function handler"
  type        = string
  default     = "index.lambda_handler"
}

variable "runtime" {
  description = "Lambda runtime"
  type        = string
  default     = "python3.11"
}

variable "timeout" {
  description = "Lambda timeout in seconds"
  type        = number
  default     = 60
}

variable "memory_size" {
  description = "Lambda memory size in MB"
  type        = number
  default     = 256
}

variable "filename" {
  description = "Path to the Lambda deployment package (if pre-built)"
  type        = string
  default     = ""
}

variable "source_code_hash" {
  description = "Base64-encoded SHA256 hash of the package file"
  type        = string
  default     = ""
}

variable "source_dir" {
  description = "Path to the source directory to be zipped (alternative to filename)"
  type        = string
  default     = ""
}

variable "output_path" {
  description = "Output path for the generated zip file"
  type        = string
  default     = ""
}

variable "environment_variables" {
  description = "Environment variables for the Lambda function"
  type        = map(string)
  default     = {}
}

variable "subnet_ids" {
  description = "List of subnet IDs for VPC configuration"
  type        = list(string)
  default     = []
}

variable "security_group_ids" {
  description = "List of security group IDs for VPC configuration (used if create_security_group is false)"
  type        = list(string)
  default     = []
}

variable "create_security_group" {
  description = "Whether to create a security group for the Lambda function"
  type        = bool
  default     = true
}

variable "vpc_id" {
  description = "VPC ID where Lambda function will be deployed (required if create_security_group is true and subnet_ids is not empty)"
  type        = string
  default     = ""
}

variable "additional_policy_json" {
  description = "Additional IAM policy JSON for the Lambda function"
  type        = string
  default     = ""
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 14
}

variable "create_alias" {
  description = "Whether to create an alias for the Lambda function"
  type        = bool
  default     = true
}

variable "alias_name" {
  description = "Name of the Lambda function alias"
  type        = string
  default     = "live"
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}