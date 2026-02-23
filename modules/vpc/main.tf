resource "aws_vpc" "this" {
  cidr_block = var.vpc_cidr
  tags = {
    Name = var.vpc_name
  }
}

resource "aws_subnet" "this-public-subnet" {
  vpc_id     = aws_vpc.this.id
  cidr_block = var.public_subnet_cidr
  tags = {
    Name = "${var.vpc_name}-public-subnet"
  }
}

resource "aws_internet_gateway" "this-igw" {
  vpc_id = aws_vpc.this.id
  tags = {
    Name = "${var.vpc_name}-igw"
  }
}

resource "aws_route_table" "this-public-rt" {
  vpc_id = aws_vpc.this.id
  tags = {
    Name = "${var.vpc_name}-public-rt"
  }
}

resource "aws_route_table_association" "this-public-rt-association" {
  subnet_id      = aws_subnet.this-public-subnet.id
  route_table_id = aws_route_table.this-public-rt.id
}

resource "aws_route" "this-public-route" {
  route_table_id         = aws_route_table.this-public-rt.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.this-igw.id
}
