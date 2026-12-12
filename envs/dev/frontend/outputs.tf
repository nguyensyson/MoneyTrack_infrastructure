# Dùng các giá trị này trong GitHub Actions

output "site_url" {
  value = module.site.url
}

output "bucket_name" {
  value = module.site.bucket_name
}

output "distribution_id" {
  value = module.site.distribution_id
}

# Dùng khi viết policy cho IAM role deploy
output "bucket_arn" {
  value = module.site.bucket_arn
}

output "distribution_arn" {
  value = module.site.distribution_arn
}
