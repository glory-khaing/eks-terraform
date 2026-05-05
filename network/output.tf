output "vpcid" {
  value = aws_vpc.main.id
}

output "private_subnet_ids" {
  value = [aws_subnet.subnet[2].id, aws_subnet.subnet[3].id]
}

output "public_subnet_ids" {
  value = [aws_subnet.subnet[0].id, aws_subnet.subnet[1].id]
}