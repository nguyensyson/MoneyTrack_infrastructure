# Sơ đồ: ../../../FE_diagram.drawio

locals {
  name = "${var.project}-${var.environment}-fe"
}

data "aws_caller_identity" "current" {}

module "site" {
  source = "../../../modules/static-site"

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  name             = local.name
  bucket_name      = "${local.name}-${data.aws_caller_identity.current.account_id}"
  domain_name      = var.domain_name
  hosted_zone_name = var.hosted_zone_name
}
