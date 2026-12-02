output "vpc_id" {
  value = aws_vpc.clc_vpc.id
}

output "igw_id" {
  value = aws_internet_gateway.gw_clc_vpc.id
}

output "public_rt_id" {
  value = aws_route_table.public_rt.id
}

output "public_subnet_1a_id" {
  value = aws_subnet.public_subnet_1a.id
}

output "private_subnet_1a_id" {
  value = aws_subnet.private_subnet_1a.id
}

output "rt_pub_assoc_1a_id" {
  value = aws_route_table_association.rt_pub_association_subnet_1a.id
}

output "eip_nat_gw_1a_id" {
  value = aws_eip.eip_nat_gw_1a.id
}

output "nat_gw_1a_id" {
  value = aws_nat_gateway.nat_gw_1a.id
}

output "private_rt_1a_id" {
  value = aws_route_table.private_rt_1a.id
}

output "rt_priv_assoc_1a_id" {
  value = aws_route_table_association.rt_priv_association_subnet_1a.id
}

output "public_subnet_1c_id" {
  value = aws_subnet.public_subnet_1c.id
}

output "private_subnet_1c_id" {
  value = aws_subnet.private_subnet_1c.id
}

output "rt_pub_assoc_1c_id" {
  value = aws_route_table_association.rt_pub_association_subnet_1c.id
}

output "eip_nat_gw_1c_id" {
  value = aws_eip.eip_nat_gw_1c.id
}

output "nat_gw_1c_id" {
  value = aws_nat_gateway.nat_gw_1c.id
}

output "private_rt_1c_id" {
  value = aws_route_table.private_rt_1c.id
}

output "rt_priv_assoc_1c_id" {
  value = aws_route_table_association.rt_priv_association_subnet_1c.id
}
