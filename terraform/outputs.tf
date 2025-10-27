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
