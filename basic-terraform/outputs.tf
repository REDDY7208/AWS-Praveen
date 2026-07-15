output "aws_security_group" {
    description = "security-group"
    value = aws_security_group.aws_sg.id
  
}
output "aws_instance" {
    description = "instance id"
    value = aws_instance.praveen[*].id


}

output "instance_public_ip" {
    description = "public ip address"
    value = aws_instance.praveen[*].public_ip
  
}
output "instance_private_ip" {
    description = "private ip address"
    value = aws_instance.praveen[*].private_ip
  
}