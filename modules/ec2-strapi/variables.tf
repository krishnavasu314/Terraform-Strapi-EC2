variable "project_name" { type = string }
variable "vpc_id" { type = string }
variable "subnet_id" { type = string }
variable "instance_type" { type = string }
variable "root_volume_size" { type = number }
variable "private_key_path" { type = string }
variable "ssh_ingress_cidr" { type = string }
variable "strapi_ingress_cidr" { type = string }
