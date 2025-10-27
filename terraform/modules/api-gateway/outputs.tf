output "api_id" {
  description = "ID of the API Gateway REST API"
  value       = aws_api_gateway_rest_api.api.id
}

output "api_endpoint" {
  description = "Endpoint URL of the API Gateway"
  value       = aws_api_gateway_stage.api.invoke_url
}

output "api_execution_arn" {
  description = "Execution ARN of the API Gateway"
  value       = aws_api_gateway_rest_api.api.execution_arn
}

output "api_key_id" {
  description = "ID of the API key (if created)"
  value       = var.require_api_key ? aws_api_gateway_api_key.key[0].id : null
}

output "api_key_value" {
  description = "Value of the API key (if created)"
  value       = var.require_api_key ? aws_api_gateway_api_key.key[0].value : null
  sensitive   = true
}

output "api_key_ssm_parameter" {
  description = "SSM Parameter name where API key is stored (if configured)"
  value       = var.require_api_key && var.store_api_key_in_ssm ? aws_ssm_parameter.api_key[0].name : null
}

output "stage_name" {
  description = "Name of the deployment stage"
  value       = aws_api_gateway_stage.api.stage_name
}

output "cloudwatch_log_group" {
  description = "CloudWatch log group name for API Gateway"
  value       = aws_cloudwatch_log_group.api_gateway.name
}

output "usage_plan_id" {
  description = "ID of the usage plan (if created)"
  value       = var.require_api_key ? aws_api_gateway_usage_plan.plan[0].id : null
}