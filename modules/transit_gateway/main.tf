resource "aws_ec2_transit_gateway" "this" {
  description = "multiple vpcs transit gateway"
  tags = {
    Name = var.tgw_name
  }
}

resource "aws_ec2_transit_gateway_vpc_attachment" "this" {
  for_each = {for vpc in var.vpcs : vpc.name => vpc}

  transit_gateway_id = aws_ec2_transit_gateway.this.id
  vpc_id = each.value.vpc_id
  subnet_ids = [each.value.subnet_id]

  tags = {
    Name = "${each.key}-tgw-attachment"
  }

}