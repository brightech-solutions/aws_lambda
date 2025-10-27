# Backend configuration for Terraform state management
# Uncomment and configure after creating the S3 bucket and DynamoDB table
# 
# terraform {
#   backend "s3" {
#     bucket         = "your-terraform-state-bucket-name"
#     key            = "lambda-function/terraform.tfstate"
#     region         = "us-east-1"
#     encrypt        = true
#     dynamodb_table = "terraform-state-lock"
#   }
# }