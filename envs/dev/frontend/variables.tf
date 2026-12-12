variable "aws_region" {
  type    = string
  default = "ap-southeast-1"
}

variable "project" {
  type    = string
  default = "moneytrack"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "domain_name" {
  description = "Ví dụ app.example.com. Rỗng = dùng domain *.cloudfront.net"
  type        = string
  default     = ""
}

variable "hosted_zone_name" {
  description = "Ví dụ example.com"
  type        = string
  default     = ""
}
