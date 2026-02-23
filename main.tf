module "vpc_1" {
  source             = "./modules/vpc"
  vpc_name           = var.vpc_1_name
  vpc_cidr           = "10.0.0.0/16"
  public_subnet_cidr = "10.0.1.0/24"
}

module "vpc_2" {
  source             = "./modules/vpc"
  vpc_name           = var.vpc_2_name
  vpc_cidr           = "10.1.0.0/16"
  public_subnet_cidr = "10.1.1.0/24"
}

module "vpc_3" {
  source             = "./modules/vpc"
  vpc_name           = var.vpc_3_name
  vpc_cidr           = "10.2.0.0/16"
  public_subnet_cidr = "10.2.1.0/24"
}

module "tgw" {
  source   = "./modules/transit_gateway"
  tgw_name = "my-tgw"
  vpcs = [
    {
      name      = var.vpc_1_name
      vpc_id    = module.vpc_1.vpc_id
      subnet_id = module.vpc_1.public_subnet_id
    },

    {
      name      = var.vpc_2_name
      vpc_id    = module.vpc_2.vpc_id
      subnet_id = module.vpc_2.public_subnet_id
    },

    {
      name      = var.vpc_3_name
      vpc_id    = module.vpc_3.vpc_id
      subnet_id = module.vpc_3.public_subnet_id
    }
  ]
}

#-----------------------------------------------------
# add a customer gateway simulating an on-prem device and add a route to the tgw
#-----------------------------------------------------


resource "aws_customer_gateway" "this" {
  bgp_asn    = 65000        # dummy ASN for on-prem
  ip_address = "1.2.3.4"   # dummy public IP simulating on-prem device
  type       = "ipsec.1"

  tags = {
    Name = "dummy-on-prem-cgw"
  }
}

resource "aws_vpn_connection" "this" {
  customer_gateway_id = aws_customer_gateway.this.id
  transit_gateway_id  = module.tgw.tgw_id
  type                = "ipsec.1"

  tags = {
    Name = "dummy-onprem-vpn"
  }
}

# wait for the VPN attachment to be created before trying to add a name tag to it
# before it didn't create a Name tag
data "aws_ec2_transit_gateway_vpn_attachment" "this" {
  transit_gateway_id = module.tgw.tgw_id
  vpn_connection_id  = aws_vpn_connection.this.id
}

resource "aws_ec2_tag" "vpn_attachment_name" {
  resource_id = data.aws_ec2_transit_gateway_vpn_attachment.this.id
  key         = "Name"
  value       = "dummy-onprem-vpn-tgw-attachment"
}


#-----------------------------------------------------
# add routes to each vpc-1 route table to route traffic to the other vpcs via the tgw
#-----------------------------------------------------
resource "aws_route" "vpc_1_to_vpc_2" {
  route_table_id         = module.vpc_1.route_table_id
  destination_cidr_block = module.vpc_2.vpc_cidr
  transit_gateway_id     = module.tgw.tgw_id
}

resource "aws_route" "vpc_1_to_vpc_3" {
  route_table_id         = module.vpc_1.route_table_id
  destination_cidr_block = module.vpc_3.vpc_cidr
  transit_gateway_id     = module.tgw.tgw_id
}

resource "aws_route" "vpc_1_to_customer_gateway" {
  route_table_id         = module.vpc_1.route_table_id
  destination_cidr_block = "192.168.0.0/16" # dummy on-prem CIDR
  transit_gateway_id     = module.tgw.tgw_id
 
}

#-----------------------------------------------------
# add routes to each vpc-2 route table to route traffic to the other vpcs via the tgw
#-----------------------------------------------------
resource "aws_route" "vpc_2_to_vpc_1" {
  route_table_id         = module.vpc_2.route_table_id
  destination_cidr_block = module.vpc_1.vpc_cidr
  transit_gateway_id     = module.tgw.tgw_id
}

resource "aws_route" "vpc_2_to_vpc_3" {
  route_table_id         = module.vpc_2.route_table_id
  destination_cidr_block = module.vpc_3.vpc_cidr
  transit_gateway_id     = module.tgw.tgw_id
}

resource "aws_route" "vpc_2_to_customer_gateway" {
  route_table_id         = module.vpc_2.route_table_id
  destination_cidr_block = "192.168.0.0/16" # dummy on-prem CIDR
  transit_gateway_id     = module.tgw.tgw_id
 
}

#-----------------------------------------------------
# add routes to each vpc-3 route table to route traffic to the other vpcs
#-----------------------------------------------------
resource "aws_route" "vpc_3_to_vpc_1" {
  route_table_id         = module.vpc_3.route_table_id
  destination_cidr_block = module.vpc_1.vpc_cidr
  transit_gateway_id     = module.tgw.tgw_id
}

resource "aws_route" "vpc_3_to_vpc_2" {
  route_table_id         = module.vpc_3.route_table_id
  destination_cidr_block = module.vpc_2.vpc_cidr
  transit_gateway_id     = module.tgw.tgw_id
}

resource "aws_route" "vpc_3_to_customer_gateway" {
  route_table_id         = module.vpc_3.route_table_id
  destination_cidr_block = "192.168.0.0/16" # dummy on-prem CIDR
  transit_gateway_id     = module.tgw.tgw_id
 
}