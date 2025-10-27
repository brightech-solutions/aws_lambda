output "lambda_function_name" {
  description = "Name of the Lambda function"
  value       = module.lambda.function_name
}

output "lambda_function_arn" {
  description = "ARN of the Lambda function"
  value       = module.lambda.function_arn
}

output "lambda_function_invoke_arn" {
  description = "Invoke ARN of the Lambda function"
  value       = module.lambda.invoke_arn
}

output "lambda_function_version" {
  description = "Version of the Lambda function"
  value       = module.lambda.function_version
}

output "lambda_function_last_modified" {
  description = "Last modified timestamp of the Lambda function"
  value       = module.lambda.function_last_modified
}

output "lambda_role_arn" {
  description = "ARN of the Lambda execution role"
  value       = module.lambda.role_arn
}

output "lambda_role_name" {
  description = "Name of the Lambda execution role"
  value       = module.lambda.role_name
}

output "lambda_security_group_id" {
  description = "ID of the Lambda security group"
  value       = module.lambda.security_group_id
}

output "lambda_log_group_name" {
  description = "Name of the CloudWatch log group"
  value       = module.lambda.log_group_name
}

output "lambda_alias_name" {
  description = "Name of the Lambda function alias"
  value       = module.lambda.alias_name
}

output "lambda_alias_arn" {
  description = "ARN of the Lambda function alias"
  value       = module.lambda.alias_arn
}

# API Gateway Outputs (conditional)
output "api_gateway_endpoint" {
  description = "API Gateway endpoint URL (if created)"
  value       = var.create_api_gateway ? module.api_gateway[0].api_endpoint : null
}

output "api_gateway_api_key" {
  description = "API Gateway API key value (if created)"
  value       = var.create_api_gateway && var.api_require_key ? module.api_gateway[0].api_key_value : null
  sensitive   = true
}

output "api_gateway_api_key_id" {
  description = "API Gateway API key ID (if created)"
  value       = var.create_api_gateway && var.api_require_key ? module.api_gateway[0].api_key_id : null
}

output "api_gateway_stage" {
  description = "API Gateway deployment stage (if created)"
  value       = var.create_api_gateway ? module.api_gateway[0].stage_name : null
}

output "api_gateway_ssm_parameter" {
  description = "SSM Parameter name where API key is stored (if configured)"
  value       = var.create_api_gateway && var.api_require_key && var.api_store_key_in_ssm ? module.api_gateway[0].api_key_ssm_parameter : null
}

output "api_gateway_usage_example" {
  description = "Example of how to call the API (if created)"
  value = var.create_api_gateway ? (
    var.api_require_key ? 
    "curl -X GET ${module.api_gateway[0].api_endpoint}/your-endpoint -H 'x-api-key: <YOUR_API_KEY>'" :
    "curl -X GET ${module.api_gateway[0].api_endpoint}/your-endpoint"
  ) : null
}
