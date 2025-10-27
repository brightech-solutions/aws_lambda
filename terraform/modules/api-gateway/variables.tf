variable "api_name" {
  description = "Name of the API Gateway"
  type        = string
}

variable "api_description" {
  description = "Description of the API Gateway"
  type        = string
  default     = "API Gateway for Lambda function"
}

variable "stage_name" {
  description = "Deployment stage name"
  type        = string
  default     = "prod"
}

variable "endpoint_type" {
  description = "API Gateway endpoint type (EDGE, REGIONAL, or PRIVATE)"
  type        = string
  default     = "REGIONAL"
}

variable "lambda_function_name" {
  description = "Name of the Lambda function to integrate"
  type        = string
}

variable "lambda_invoke_arn" {
  description = "Invoke ARN of the Lambda function"
  type        = string
}

variable "require_api_key" {
  description = "Whether to require an API key for requests"
  type        = bool
  default     = true
}

variable "rate_limit" {
  description = "Number of requests per second (steady-state rate)"
  type        = number
  default     = 100
}

variable "burst_limit" {
  description = "Maximum number of requests in a burst"
  type        = number
  default     = 200
}

variable "quota_limit" {
  description = "Maximum number of requests per period"
  type        = number
  default     = 10000
}

variable "quota_period" {
  description = "Time period for quota (DAY, WEEK, or MONTH)"
  type        = string
  default     = "DAY"
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 7
}

variable "store_api_key_in_ssm" {
  description = "Whether to store the API key in SSM Parameter Store"
  type        = bool
  default     = true
}

variable "api_key_ssm_parameter_name" {
  description = "Custom SSM parameter name for API key (optional)"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}