variable "env" {
  type    = string
  default = "prd"
}

variable "vpc_name" {
  type    = string
  default = "joao-gabriel-tf"
}

variable "flow_logs_bucket_arn" {
  description = "ARN do bucket S3 privado criado no bootstrap futuro."
  type        = string
}

variable "pub_subnet_1a_name" {
  type    = string
  default = "terraform-public-subnet-1a"
}

variable "priv_subnet_1a_name" {
  type    = string
  default = "terraform-private-subnet-1a"
}

variable "pub_subnet_1c_name" {
  type    = string
  default = "terraform-public-subnet-1c"
}

variable "priv_subnet_1c_name" {
  type    = string
  default = "terraform-private-subnet-1c"
}
