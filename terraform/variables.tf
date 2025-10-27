variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "my-lambda-function"
}

variable "environment" {
  description = "Environment name (e.g., dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "aws_region" {
  description = "AWS region for deployment"
  type        = string
  default     = "us-east-1"
}

variable "vpc_id" {
  description = "VPC ID where Lambda function will be deployed"
  type        = string
}

variable "subnet_ids" {
  description = "List of subnet IDs for Lambda function"
  type        = list(string)
}

variable "lambda_runtime" {
  description = "Runtime for Lambda function"
  type        = string
  default     = "python3.11"
}

variable "lambda_handler" {
  description = "Handler for Lambda function"
  type        = string
  default     = "index.lambda_handler"
}

variable "lambda_timeout" {
  description = "Timeout for Lambda function in seconds"
  type        = number
  default     = 60
}

variable "lambda_memory_size" {
  description = "Memory size for Lambda function in MB"
  type        = number
  default     = 256
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 14
}

variable "lambda_environment_variables" {
  description = "Environment variables for Lambda function"
  type        = map(string)
  default = {
    LOG_LEVEL = "INFO"
  }
}

variable "create_additional_policy" {
  description = "Whether to create additional IAM policy for Lambda"
  type        = bool
  default     = false
}

variable "s3_bucket_name" {
  description = "S3 bucket name for Lambda to access (if create_additional_policy is true)"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Common tags for all resources"
  type        = map(string)
  default = {
    Terraform   = "true"
    ManagedBy   = "terraform"
  }
}
