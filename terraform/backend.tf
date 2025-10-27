# Backend configuration for Terraform state management
# Uncomment and configure after creating the S3 bucket and DynamoDB table
# 
# terraform {
#   backend "s3" {
#     bucket         = "update-with-your-bucket-name"
#     key            = "lambda-function/terraform.tfstate"
#     region         = "us-west-2"
#     encrypt        = true
#     dynamodb_table = "terraform-state-lock"
#   }
# }