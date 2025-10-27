# Lambda Function Module

# Create zip file for Lambda function if source_dir is provided
data "archive_file" "lambda_zip" {
  count       = var.source_dir != "" ? 1 : 0
  type        = "zip"
  source_dir  = var.source_dir
  output_path = var.output_path != "" ? var.output_path : "${path.module}/lambda_function.zip"
}

# Lambda Function
resource "aws_lambda_function" "this" {
  function_name    = var.function_name
  role            = aws_iam_role.lambda_role.arn
  handler         = var.handler
  runtime         = var.runtime
  timeout         = var.timeout
  memory_size     = var.memory_size
  
  # Use provided filename or the generated zip
  filename         = var.filename != "" ? var.filename : (var.source_dir != "" ? data.archive_file.lambda_zip[0].output_path : null)
  source_code_hash = var.source_code_hash != "" ? var.source_code_hash : (var.source_dir != "" ? data.archive_file.lambda_zip[0].output_base64sha256 : null)

  dynamic "environment" {
    for_each = length(var.environment_variables) > 0 ? [1] : []
    content {
      variables = var.environment_variables
    }
  }

  dynamic "vpc_config" {
    for_each = length(var.subnet_ids) > 0 ? [1] : []
    content {
      subnet_ids         = var.subnet_ids
      security_group_ids = var.create_security_group ? [aws_security_group.lambda_sg[0].id] : var.security_group_ids
    }
  }

  depends_on = [
    aws_iam_role_policy_attachment.lambda_logs,
    aws_iam_role_policy_attachment.lambda_vpc_execution,
    aws_cloudwatch_log_group.lambda_log_group,
  ]

  tags = var.tags
}

# IAM Role for Lambda
resource "aws_iam_role" "lambda_role" {
  name = "${var.function_name}-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })

  tags = var.tags
}

# Attach VPC execution policy if VPC is configured
resource "aws_iam_role_policy_attachment" "lambda_vpc_execution" {
  count      = length(var.subnet_ids) > 0 ? 1 : 0
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
}

# CloudWatch Log Group
resource "aws_cloudwatch_log_group" "lambda_log_group" {
  name              = "/aws/lambda/${var.function_name}"
  retention_in_days = var.log_retention_days

  tags = var.tags
}

# IAM policy for Lambda logging
resource "aws_iam_policy" "lambda_logging" {
  name        = "${var.function_name}-logging"
  path        = "/"
  description = "IAM policy for logging from Lambda function ${var.function_name}"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:log-group:/aws/lambda/${var.function_name}:*"
      }
    ]
  })

  tags = var.tags
}

# Attach logging policy to Lambda role
resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_logging.arn
}

# Additional custom IAM policy if provided
resource "aws_iam_role_policy" "lambda_additional_policy" {
  count = var.additional_policy_json != "" ? 1 : 0
  name  = "${var.function_name}-additional-policy"
  role  = aws_iam_role.lambda_role.id

  policy = var.additional_policy_json
}

# Security Group for Lambda (optional)
resource "aws_security_group" "lambda_sg" {
  count       = var.create_security_group && length(var.subnet_ids) > 0 ? 1 : 0
  name        = "${var.function_name}-sg"
  description = "Security group for Lambda function ${var.function_name}"
  vpc_id      = var.vpc_id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound traffic"
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.function_name}-sg"
    }
  )
}

# Lambda function alias (optional)
resource "aws_lambda_alias" "this" {
  count            = var.create_alias ? 1 : 0
  name             = var.alias_name
  description      = "Alias for ${var.function_name}"
  function_name    = aws_lambda_function.this.function_name
  function_version = "$LATEST"
}