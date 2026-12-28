output "azs_info" {
  value = data.aws_availability_zones.available
}

output "subnets_info" {
  value = aws_subnet.public
}
output "vpc_info" {
  value = aws_vpc.main
}

output "aws_route_tables" {
  value = data.aws_route_tables.default
}