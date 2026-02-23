output "tgw_id" {
  description = "id for tgw"
  value = aws_ec2_transit_gateway.this.id
}

output "tgw_attachment_ids" {
  description = "map of vpc name to tgw attachment id"
  value = { for k, v in aws_ec2_transit_gateway_vpc_attachment.this : k => v.id }
}


# {
#   "vpc-1" = "tgw-attach-abc"
#   "vpc-2" = "tgw-attach-def"
#   "vpc-3" = "tgw-attach-ghi"
# }