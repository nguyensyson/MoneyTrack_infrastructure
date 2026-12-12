# Backend không dùng được biến. Thay <ACCOUNT_ID> bằng output `state_bucket` của bootstrap.
terraform {
  backend "s3" {
    bucket         = "moneytrack-tfstate-<ACCOUNT_ID>"
    key            = "dev/frontend/terraform.tfstate"
    region         = "ap-southeast-1"
    encrypt        = true
    dynamodb_table = "moneytrack-tflock" # deprecated từ Terraform 1.11, xóa dòng này khi bỏ DynamoDB
    use_lockfile   = true                # khóa state bằng chính S3
  }
}
