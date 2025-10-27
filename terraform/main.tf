provider "aws" {
  region = var.aws_region
}

locals {
  function_name = "${var.project_name}-${var.environment}"
  common_tags = merge(
    var.tags,
    {
      Project     = var.project_name
      Environment = var.environment
    }
  )
}

# Optional: Additional IAM policy for Lambda (customize as needed)
data "aws_iam_policy_document" "lambda_additional_policy" {
  count = var.create_additional_policy ? 1 : 0
  
  # Example: Add S3 access
  statement {
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject"
    ]
    resources = [
      "arn:aws:s3:::${var.s3_bucket_name}/*"
    ]
  }
}

# Lambda Function Module
module "lambda" {
  source = "./modules/lambda"

  function_name         = local.function_name
  handler              = var.lambda_handler
  runtime              = var.lambda_runtime
  timeout              = var.lambda_timeout
  memory_size          = var.lambda_memory_size
  log_retention_days   = var.log_retention_days
  
  # Source configuration
  source_dir           = "${path.module}/../lambda"
  output_path          = "${path.module}/../lambda_function.zip"
  
  # VPC configuration
  vpc_id               = var.vpc_id
  subnet_ids           = var.subnet_ids
  create_security_group = true
  
  # Environment variables
  environment_variables = merge(
    var.lambda_environment_variables,
    {
      FUNCTION_NAME = local.function_name
      ENVIRONMENT   = var.environment
    }
  )
  
  # Additional IAM policy (optional)
  additional_policy_json = var.create_additional_policy ? data.aws_iam_policy_document.lambda_additional_policy[0].json : ""
  
  # Alias configuration
  create_alias = true
  alias_name   = "live"
  
  tags = local.common_tags
}
