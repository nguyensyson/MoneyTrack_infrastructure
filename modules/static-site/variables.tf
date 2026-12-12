variable "name" {
  type = string
}

variable "bucket_name" {
  description = "Tên bucket chứa file tĩnh, duy nhất toàn cầu"
  type        = string
}

variable "domain_name" {
  description = "Domain của web, ví dụ app.example.com. Để rỗng thì dùng domain *.cloudfront.net"
  type        = string
  default     = ""
}

variable "hosted_zone_name" {
  description = "Hosted zone Route 53 đã có sẵn, ví dụ example.com. Bắt buộc khi có domain_name"
  type        = string
  default     = ""
}

variable "price_class" {
  description = "PriceClass_200 có edge ở châu Á"
  type        = string
  default     = "PriceClass_200"
}
