output "function_arn" {
  description = "ARN of the Lambda function"
  value       = aws_lambda_function.this.arn
}

output "function_name" {
  description = "Name of the Lambda function"
  value       = aws_lambda_function.this.function_name
}

output "function_version" {
  description = "Version of the Lambda function"
  value       = aws_lambda_function.this.version
}

output "function_last_modified" {
  description = "Last modified timestamp of the Lambda function"
  value       = aws_lambda_function.this.last_modified
}

output "invoke_arn" {
  description = "Invoke ARN of the Lambda function for API Gateway integration"
  value       = aws_lambda_function.this.invoke_arn
}

output "role_arn" {
  description = "ARN of the Lambda execution role"
  value       = aws_iam_role.lambda_role.arn
}

output "role_name" {
  description = "Name of the Lambda execution role"
  value       = aws_iam_role.lambda_role.name
}

output "log_group_name" {
  description = "Name of the CloudWatch log group"
  value       = aws_cloudwatch_log_group.lambda_log_group.name
}

output "security_group_id" {
  description = "ID of the Lambda security group (if created)"
  value       = var.create_security_group && length(var.subnet_ids) > 0 ? aws_security_group.lambda_sg[0].id : null
}

output "alias_name" {
  description = "Name of the Lambda function alias (if created)"
  value       = var.create_alias ? aws_lambda_alias.this[0].name : null
}

output "alias_arn" {
  description = "ARN of the Lambda function alias (if created)"
  value       = var.create_alias ? aws_lambda_alias.this[0].arn : null
}