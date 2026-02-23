variable "tgw_name" {
  description = "name for tgw"
  type = string
}

variable "vpcs" {
  description = "list of vpcs with their name, id and subnet id to attach to transit gateway"

  type = list(object({
    name = string
    vpc_id = string
    subnet_id = string  
  }))
}