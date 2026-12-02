resource "aws_vpc" "clc_vpc" {
  cidr_block       = "172.16.0.0/16"
  instance_tenancy = "default"
  tags             = { Name = "${var.vpc_name}_${var.env}" }
}

resource "aws_flow_log" "vpc" {
  log_destination      = var.flow_logs_bucket_arn
  log_destination_type = "s3"
  traffic_type         = "ALL"
  vpc_id               = aws_vpc.clc_vpc.id
}

resource "aws_default_security_group" "default" {
  vpc_id = aws_vpc.clc_vpc.id
  tags   = { Name = "${var.vpc_name}-default-sg" }
}

resource "aws_subnet" "public_subnet_1a" {
  vpc_id            = aws_vpc.clc_vpc.id
  cidr_block        = "172.16.1.0/24"
  availability_zone = "us-east-1a"
  tags              = { Name = "${var.pub_subnet_1a_name}_${var.env}" }
}

resource "aws_subnet" "private_subnet_1a" {
  vpc_id            = aws_vpc.clc_vpc.id
  cidr_block        = "172.16.10.0/24"
  availability_zone = "us-east-1a"
  tags              = { Name = "${var.priv_subnet_1a_name}_${var.env}" }
}

resource "aws_subnet" "public_subnet_1c" {
  vpc_id            = aws_vpc.clc_vpc.id
  cidr_block        = "172.16.2.0/24"
  availability_zone = "us-east-1c"
  tags              = { Name = "${var.pub_subnet_1c_name}_${var.env}" }
}

resource "aws_subnet" "private_subnet_1c" {
  vpc_id            = aws_vpc.clc_vpc.id
  cidr_block        = "172.16.20.0/24"
  availability_zone = "us-east-1c"
  tags              = { Name = "${var.priv_subnet_1c_name}_${var.env}" }
}

resource "aws_internet_gateway" "gw_clc_vpc" {
  vpc_id = aws_vpc.clc_vpc.id
  tags   = { Name = "igw_${var.vpc_name}_${var.env}" }
}

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.clc_vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw_clc_vpc.id
  }
  tags = { Name = "public_rt_${var.env}" }
}

resource "aws_route_table_association" "rt_pub_association_subnet_1a" {
  subnet_id      = aws_subnet.public_subnet_1a.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_eip" "eip_nat_gw_1a" {
  domain = "vpc"
  tags   = { Name = "eip_nat_gw_1a_${var.env}" }
}

resource "aws_nat_gateway" "nat_gw_1a" {
  allocation_id = aws_eip.eip_nat_gw_1a.id
  subnet_id     = aws_subnet.public_subnet_1a.id
  depends_on    = [aws_internet_gateway.gw_clc_vpc]
  tags          = { Name = "nat_gw_1a_${var.env}" }
}

resource "aws_route_table" "private_rt_1a" {
  vpc_id = aws_vpc.clc_vpc.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat_gw_1a.id
  }
  tags = { Name = "private_rt_1a_${var.env}" }
}

resource "aws_route_table_association" "rt_priv_association_subnet_1a" {
  subnet_id      = aws_subnet.private_subnet_1a.id
  route_table_id = aws_route_table.private_rt_1a.id
}

resource "aws_route_table_association" "rt_pub_association_subnet_1c" {
  subnet_id      = aws_subnet.public_subnet_1c.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_eip" "eip_nat_gw_1c" {
  domain = "vpc"
  tags   = { Name = "eip_nat_gw_1c_${var.env}" }
}

resource "aws_nat_gateway" "nat_gw_1c" {
  allocation_id = aws_eip.eip_nat_gw_1c.id
  subnet_id     = aws_subnet.public_subnet_1c.id
  depends_on    = [aws_internet_gateway.gw_clc_vpc]
  tags          = { Name = "nat_gw_1c_${var.env}" }
}

resource "aws_route_table" "private_rt_1c" {
  vpc_id = aws_vpc.clc_vpc.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat_gw_1c.id
  }
  tags = { Name = "private_rt_1c_${var.env}" }
}

resource "aws_route_table_association" "rt_priv_association_subnet_1c" {
  subnet_id      = aws_subnet.private_subnet_1c.id
  route_table_id = aws_route_table.private_rt_1c.id
}
