terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.10"
    }

  }
}

provider "aws" {
  region = "eu-central-1"
  allowed_account_ids = ["[YOUR_AWS_ACCOUNT_ID]"]
}