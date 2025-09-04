# provider.tf is used to specify the provider (AWS in this case) and its configuration.
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.11.0"
    }
  }
}

# You have to configure the AWS provider with your credentials and region.
# You can use awscli 
# Use aws configure command to set up your credentials (always use IAM user credentials, not root user credentials)
provider "aws" {
  # Configuration options
  region = "us-east-1"
}
