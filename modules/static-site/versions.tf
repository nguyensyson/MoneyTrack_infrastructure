terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
      # CloudFront chỉ nhận certificate ở us-east-1
      configuration_aliases = [aws.us_east_1]
    }
  }
}
