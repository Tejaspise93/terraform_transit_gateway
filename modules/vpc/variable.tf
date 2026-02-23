variable "vpc_name" {
  description = "name of the vpc to be created"
  type = string
}

variable "vpc_cidr" {
  description = "cidr to be used for the vpc"
  type = string
}

variable "public_subnet_cidr" {
  description = "cidr to be used for the public subnet"
  type = string
}