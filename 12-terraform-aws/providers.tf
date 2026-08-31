terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }

  # Remote state (recommended beyond local demo use — state currently defaults
  # to local terraform.tfstate). Provision the bucket + lock table once
  # (e.g. via a separate bootstrap config), then uncomment:
  #
  # backend "s3" {
  #   bucket         = "your-tfstate-bucket"
  #   key            = "portfolio/12-terraform-aws/terraform.tfstate"
  #   region         = "us-east-1"
  #   dynamodb_table = "terraform-locks"
  #   encrypt        = true
  # }
}

provider "aws" {
  region = var.aws_region
}
