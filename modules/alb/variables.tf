variable "name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "subnet_ids" {
  type = list(string)
}

variable "security_group_id" {
  type = string
}

variable "app_port" {
  type = number
}

variable "health_check_path" {
  type    = string
  default = "/"
}

variable "health_check_matcher" {
  description = "HTTP code được coi là khỏe"
  type        = string
  default     = "200-399"
}
