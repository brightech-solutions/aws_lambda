# AWS Lambda Function with Terraform and GitHub Actions

This project provides a complete setup for deploying an AWS Lambda function using Terraform for infrastructure management and GitHub Actions for continuous deployment.

## 📁 Project Structure

```
.
├── lambda/                     # Lambda function code
│   └── index.py               # Main Lambda handler
├── terraform/                 # Terraform infrastructure code
│   ├── main.tf               # Main Terraform configuration (uses modules)
│   ├── variables.tf          # Variable definitions
│   ├── outputs.tf            # Output definitions
│   ├── versions.tf           # Provider version constraints
│   ├── backend.tf            # Backend configuration (for state management)
│   ├── terraform.tfvars.example # Example variables file
│   ├── modules/              # Terraform modules
│   │   ├── lambda/          # Reusable Lambda module
│   │   │   ├── main.tf      # Lambda module resources
│   │   │   ├── variables.tf # Lambda module variables
│   │   │   └── outputs.tf   # Lambda module outputs
│   │   └── api-gateway/     # Reusable API Gateway module
│   │       ├── main.tf      # API Gateway resources
│   │       ├── variables.tf # API Gateway variables
│   │       └── outputs.tf   # API Gateway outputs
│   └── state-resources/      # Terraform state management resources
│       └── main.tf          # S3 bucket and DynamoDB table for state
├── .github/
│   └── workflows/
│       └── deploy-lambda.yml  # GitHub Actions deployment workflow
├── .gitignore                 # Git ignore file
└── README.md                  # This file
```

## 🚀 Prerequisites

- AWS CLI configured with appropriate credentials
- Terraform >= 1.0
- Python 3.11 (for local testing)
- An existing VPC with subnets in your AWS account
- GitHub repository (for GitHub Actions deployment)

## 📦 Initial Setup

### Step 1: Create Terraform State Management Resources

Before deploying the Lambda function, you need to set up the S3 bucket and DynamoDB table for Terraform state management. This step uses local state and doesn't require any backend configuration.

1. Navigate to the state resources directory:
   ```bash
   cd terraform/state-resources
   ```

2. Initialize Terraform (this will use local state):
   ```bash
   terraform init
   ```

3. Create a `terraform.tfvars` file with your desired bucket name:
   ```hcl
   state_bucket_name = "your-unique-terraform-state-bucket-name"  # Must be globally unique
   aws_region        = "us-east-1"  # Change to your preferred region
   ```

4. Apply the configuration:
   ```bash
   terraform plan
   terraform apply
   ```

5. Note the outputs - you'll need the bucket name for the next step:
   ```bash
   terraform output
   ```

**Note:** This creates the S3 bucket and DynamoDB table that will be used to store the Terraform state for your main Lambda infrastructure. The state for these resources themselves is stored locally in `terraform.tfstate`.

**Important:** Keep the `terraform.tfstate` file in the `state-resources` directory safe. You'll need it if you ever want to destroy these resources. Consider backing it up or checking it into a separate private repository.

### Step 2: Configure Terraform Backend

1. Navigate back to the main terraform directory:
   ```bash
   cd ..
   ```

2. Edit `backend.tf` and uncomment the backend configuration, replacing the placeholder values:
   ```hcl
   terraform {
     backend "s3" {
       bucket         = "your-terraform-state-bucket-name"  # From Step 1
       key            = "lambda-function/terraform.tfstate"
       region         = "us-east-1"  # Your AWS region
       encrypt        = true
       dynamodb_table = "terraform-state-lock"
     }
   }
   ```

### Step 3: Deploy the Lambda Function Infrastructure

1. Copy the example variables file and update with your configuration:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```
   
2. Edit `terraform.tfvars` with your actual values:
   - Update `vpc_id` with your existing VPC ID
   - Update `subnet_ids` with your existing subnet IDs
   - Modify other variables as needed for your use case

3. Initialize Terraform with the backend:
   ```bash
   terraform init
   ```

4. Plan and apply the infrastructure:
   ```bash
   terraform plan
   terraform apply
   ```

5. Save the outputs for reference:
   ```bash
   terraform output > outputs.txt
   ```

## 🌐 Optional API Gateway

The project includes an optional API Gateway module that can expose your Lambda function as an HTTP API.

### Enabling API Gateway

1. In your `terraform.tfvars`, set:
   ```hcl
   create_api_gateway = true
   ```

2. Configure API Gateway settings:
   ```hcl
   # API Configuration
   api_stage_name     = "prod"       # Deployment stage
   api_endpoint_type  = "REGIONAL"   # EDGE, REGIONAL, or PRIVATE
   api_require_key    = true          # Require API key
   api_store_key_in_ssm = true        # Store key in SSM
   
   # Rate Limiting
   api_rate_limit   = 100    # Requests per second
   api_burst_limit  = 200    # Maximum burst
   api_quota_limit  = 10000  # Total requests per period
   api_quota_period = "DAY"  # DAY, WEEK, or MONTH
   ```

3. Apply Terraform:
   ```bash
   terraform apply
   ```

4. After deployment, you'll get:
   - **API Endpoint URL**: The base URL for your API
   - **API Key**: Required header value (if enabled)
   - **SSM Parameter**: Location where API key is stored

### Using the API

With API key required:
```bash
curl -X POST https://your-api-id.execute-api.region.amazonaws.com/prod/your-path \
  -H "x-api-key: YOUR_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"key": "value"}'
```

Without API key:
```bash
curl -X GET https://your-api-id.execute-api.region.amazonaws.com/prod/your-path
```

### Retrieving the API Key

From Terraform output:
```bash
terraform output -raw api_gateway_api_key
```

From SSM Parameter Store:
```bash
aws ssm get-parameter \
  --name "/prod/api-gateway/my-lambda-function-dev-api/api-key" \
  --with-decryption \
  --query 'Parameter.Value' \
  --output text
```

## 🔄 GitHub Actions Deployment

The GitHub Actions workflow automatically deploys the Lambda function whenever code is pushed to the `main` branch.

### Setup GitHub Secrets

Add the following secrets to your GitHub repository (Settings → Secrets and variables → Actions):

- `AWS_ACCESS_KEY_ID`: Your AWS access key ID
- `AWS_SECRET_ACCESS_KEY`: Your AWS secret access key

### Update Workflow Configuration

Edit `.github/workflows/deploy-lambda.yml` and update the environment variables:

```yaml
env:
  AWS_REGION: us-east-1  # Your AWS region
  LAMBDA_FUNCTION_NAME: my-lambda-function-dev  # Your function name (from Terraform outputs)
```

### How the GitHub Action Works

The deployment workflow performs the following steps:

1. **Checkout Code**: Retrieves the latest code from the repository
2. **Configure AWS Credentials**: Sets up AWS authentication using the provided secrets
3. **Create Deployment Package**: Zips the Lambda function code (and installs dependencies if `requirements.txt` exists)
4. **Update Function Code**: Uploads the new zip file to the existing Lambda function
5. **Wait for Update**: Ensures the function is in an active state
6. **Publish Version** (on main branch): Creates a new numbered version of the function
7. **Update Alias**: Points the 'live' alias to the new version
8. **Test Function**: Invokes the function with a test payload to verify deployment
9. **Create Summary**: Generates a deployment report in the GitHub Actions summary

### Manual Deployment

You can also trigger the deployment manually:

1. Go to Actions tab in your GitHub repository
2. Select "Deploy Lambda Function" workflow
3. Click "Run workflow"
4. Select the branch and click "Run workflow"

## 🧪 Testing the Lambda Function

### Unit Testing

The Lambda function includes comprehensive unit tests using pytest.

1. Install test dependencies:
   ```bash
   cd lambda
   pip install -r requirements-test.txt
   ```

2. Run all tests:
   ```bash
   make test
   # or directly with pytest
   pytest tests/
   ```

3. Run tests with coverage:
   ```bash
   make test-coverage
   # Coverage report will be in htmlcov/index.html
   ```

4. Run specific test categories:
   ```bash
   make test-unit        # Run unit tests only
   make test-integration # Run integration tests only
   ```

### Test Structure

The function has been refactored for better testability:
- `LambdaProcessor` class: Contains business logic, easily testable
- `create_response` function: Standardizes response formatting
- `lambda_handler` function: Thin wrapper that orchestrates the processing

Test coverage includes:
- ✅ Direct Lambda invocations
- ✅ API Gateway events
- ✅ SQS message processing
- ✅ Error handling and validation
- ✅ Environment variable configuration

### Local Testing

1. Quick function test:
   ```python
   from index import lambda_handler
   from unittest.mock import Mock
   
   # Create test event
   event = {"test": "data"}
   
   # Create mock context
   context = Mock()
   context.request_id = 'test-123'
   context.function_name = 'my-function'
   
   # Execute function
   response = lambda_handler(event, context)
   print(response)
   ```

2. Test different event types:
   ```python
   # API Gateway event
   api_event = {
       'httpMethod': 'GET',
       'path': '/api/users',
       'body': None
   }
   
   # SQS event
   sqs_event = {
       'Records': [
           {'body': 'Message 1'},
           {'body': 'Message 2'}
       ]
   }
   ```

### AWS Console Testing

1. Navigate to the Lambda function in AWS Console
2. Click on the "Test" tab
3. Create a new test event or use an existing template
4. Click "Test" to execute

### CLI Testing

```bash
aws lambda invoke \
  --function-name my-lambda-function-dev \
  --payload '{"test": "data"}' \
  --cli-binary-format raw-in-base64-out \
  response.json

cat response.json
```

## 📊 Monitoring

### CloudWatch Logs

View function logs in CloudWatch:

```bash
aws logs tail /aws/lambda/my-lambda-function-dev --follow
```

Or navigate to CloudWatch Logs in the AWS Console.

### Metrics

Monitor function performance in CloudWatch Metrics:
- Invocations
- Duration
- Errors
- Throttles
- Concurrent Executions

## 🔐 Adding Custom IAM Permissions

By default, the Lambda function only has basic execution permissions. To grant access to additional AWS services, you need to modify the IAM policy configuration.

### Method 1: Using the Additional Policy (Recommended)

1. **Edit `terraform/main.tf`** to customize the `lambda_additional_policy` data source:

```hcl
# Example: Adding permissions for SQS, DynamoDB, and S3
data "aws_iam_policy_document" "lambda_additional_policy" {
  count = var.create_additional_policy ? 1 : 0
  
  # SQS permissions
  statement {
    effect = "Allow"
    actions = [
      "sqs:SendMessage",
      "sqs:ReceiveMessage",
      "sqs:DeleteMessage",
      "sqs:GetQueueAttributes"
    ]
    resources = [
      "arn:aws:sqs:${var.aws_region}:*:my-queue-name",
      "arn:aws:sqs:${var.aws_region}:*:another-queue-*"
    ]
  }
  
  # DynamoDB permissions
  statement {
    effect = "Allow"
    actions = [
      "dynamodb:GetItem",
      "dynamodb:PutItem",
      "dynamodb:Query",
      "dynamodb:Scan",
      "dynamodb:UpdateItem",
      "dynamodb:DeleteItem"
    ]
    resources = [
      "arn:aws:dynamodb:${var.aws_region}:*:table/MyTable",
      "arn:aws:dynamodb:${var.aws_region}:*:table/MyTable/index/*"
    ]
  }
  
  # S3 permissions
  statement {
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
      "s3:ListBucket"
    ]
    resources = [
      "arn:aws:s3:::my-bucket-name/*",
      "arn:aws:s3:::my-bucket-name"
    ]
  }
  
  # Secrets Manager permissions
  statement {
    effect = "Allow"
    actions = [
      "secretsmanager:GetSecretValue",
      "secretsmanager:DescribeSecret"
    ]
    resources = [
      "arn:aws:secretsmanager:${var.aws_region}:*:secret:my-secret-*"
    ]
  }
  
  # SNS permissions
  statement {
    effect = "Allow"
    actions = [
      "sns:Publish",
      "sns:Subscribe"
    ]
    resources = [
      "arn:aws:sns:${var.aws_region}:*:my-topic"
    ]
  }
}
```

2. **Enable the additional policy** in your `terraform.tfvars`:
```hcl
create_additional_policy = true
```

3. **Apply the changes**:
```bash
terraform apply
```

### Method 2: Direct Module Modification

For more complex permissions, you can pass a complete policy JSON directly to the Lambda module:

1. **Create a separate policy file** `terraform/lambda_policy.tf`:

```hcl
data "aws_iam_policy_document" "custom_lambda_policy" {
  # Add all your custom statements here
  statement {
    effect = "Allow"
    actions = ["service:*"]
    resources = ["arn:aws:service:region:account:resource"]
  }
}
```

2. **Update the Lambda module call** in `terraform/main.tf`:

```hcl
module "lambda" {
  source = "./modules/lambda"
  
  # ... other configuration ...
  
  # Pass the custom policy JSON
  additional_policy_json = data.aws_iam_policy_document.custom_lambda_policy.json
}
```

### Common Service Permissions Examples

#### SQS (Simple Queue Service)
```hcl
statement {
  effect = "Allow"
  actions = [
    "sqs:SendMessage",
    "sqs:ReceiveMessage",
    "sqs:DeleteMessage",
    "sqs:GetQueueAttributes",
    "sqs:GetQueueUrl"
  ]
  resources = ["arn:aws:sqs:region:account-id:queue-name"]
}
```

#### DynamoDB
```hcl
statement {
  effect = "Allow"
  actions = [
    "dynamodb:BatchGetItem",
    "dynamodb:GetItem",
    "dynamodb:Query",
    "dynamodb:Scan",
    "dynamodb:BatchWriteItem",
    "dynamodb:PutItem",
    "dynamodb:UpdateItem",
    "dynamodb:DeleteItem"
  ]
  resources = [
    "arn:aws:dynamodb:region:account-id:table/table-name",
    "arn:aws:dynamodb:region:account-id:table/table-name/index/*"
  ]
}
```

#### EventBridge
```hcl
statement {
  effect = "Allow"
  actions = [
    "events:PutEvents"
  ]
  resources = ["arn:aws:events:region:account-id:event-bus/default"]
}
```

#### Parameter Store (SSM)
```hcl
statement {
  effect = "Allow"
  actions = [
    "ssm:GetParameter",
    "ssm:GetParameters",
    "ssm:GetParametersByPath"
  ]
  resources = ["arn:aws:ssm:region:account-id:parameter/path/*"]
}

# For encrypted parameters
statement {
  effect = "Allow"
  actions = [
    "kms:Decrypt"
  ]
  resources = ["arn:aws:kms:region:account-id:key/key-id"]
}
```

#### RDS/Aurora
```hcl
statement {
  effect = "Allow"
  actions = [
    "rds:DescribeDBInstances",
    "rds:DescribeDBClusters",
    "rds-data:ExecuteStatement",
    "rds-data:BatchExecuteStatement"
  ]
  resources = ["*"]
}
```

### Best Practices for IAM Permissions

1. **Principle of Least Privilege**: Only grant the minimum permissions required
2. **Use Specific Resources**: Avoid using `"*"` for resources when possible
3. **Environment-Specific Permissions**: Use variables for different environments:
   ```hcl
   resources = [
     "arn:aws:sqs:${var.aws_region}:${data.aws_caller_identity.current.account_id}:${var.environment}-*"
   ]
   ```
4. **Group Related Permissions**: Keep permissions for the same service in one statement
5. **Document Permissions**: Add comments explaining why each permission is needed

### Troubleshooting IAM Issues

If your Lambda function is getting permission errors:

1. **Check CloudWatch Logs**:
   ```bash
   aws logs tail /aws/lambda/my-lambda-function-dev --follow
   ```

2. **Use AWS IAM Policy Simulator** to test permissions

3. **Enable AWS X-Ray** for detailed tracing:
   ```hcl
   # In Lambda module configuration
   tracing_config {
     mode = "Active"
   }
   ```

4. **Review the effective policy**:
   ```bash
   aws iam get-role-policy --role-name my-lambda-function-dev-role --policy-name lambda-additional-policy
   ```

## 🔧 Updating the Function

### Updating Function Code

1. Modify the code in `lambda/index.py`
2. Commit and push to the `main` branch
3. GitHub Actions will automatically deploy the changes

### Updating Infrastructure

1. Modify Terraform configuration files
2. Run:
   ```bash
   cd terraform
   terraform plan
   terraform apply
   ```

### Adding Dependencies

1. Create a `requirements.txt` file in the `lambda/` directory:
   ```
   requests==2.28.1
   boto3==1.26.137
   ```

2. The GitHub Actions workflow will automatically install these dependencies during deployment

## 🗑️ Cleanup

To remove all resources:

1. Destroy the Lambda infrastructure:
   ```bash
   cd terraform
   terraform destroy
   ```

2. Optionally, destroy the state management resources:
   ```bash
   cd state-resources
   terraform destroy
   ```

   ⚠️ **Warning**: Only destroy state resources if you're sure you won't need the state files anymore.

## 🔒 Security Best Practices

1. **Use IAM Roles**: The Lambda function uses an IAM role with minimal required permissions
2. **VPC Deployment**: The function is deployed within a VPC for network isolation
3. **Encrypted State**: Terraform state is encrypted in S3
4. **State Locking**: DynamoDB table prevents concurrent state modifications
5. **Secrets Management**: Use AWS Secrets Manager or Parameter Store for sensitive data
6. **GitHub Secrets**: Never commit AWS credentials to the repository

## 🐛 Troubleshooting

### Lambda Function Not Updating

- Check GitHub Actions logs for errors
- Verify AWS credentials are correctly set in GitHub Secrets
- Ensure the Lambda function name in the workflow matches the Terraform output

### Terraform State Lock Error

If you encounter a state lock error:

```bash
terraform force-unlock <LOCK_ID>
```

### Lambda Function Timeout

Increase the timeout in `terraform.tfvars`:

```hcl
lambda_timeout = 300  # 5 minutes
```

### VPC Connectivity Issues

Ensure your Lambda function's security group has appropriate egress rules and your VPC has:
- NAT Gateway/Instance for internet access (if needed)
- VPC Endpoints for AWS services (recommended)

## 📚 Additional Resources

- [AWS Lambda Documentation](https://docs.aws.amazon.com/lambda/)
- [Terraform AWS Provider Documentation](https://registry.terraform.io/providers/hashicorp/aws/latest)
- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [AWS Lambda Best Practices](https://docs.aws.amazon.com/lambda/latest/dg/best-practices.html)

## 📄 License

This project is provided as-is for educational and development purposes.