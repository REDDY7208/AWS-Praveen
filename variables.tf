variable "instance_type" {
    description = "aws intance tyle like a t3 micro "
    type = string
    default = "t3.micro"
  
}
variable "key_name" {
    description = "securuity key "
    type = string
    default = "reddy"
  
}

variable "aws_security_group" {
    description ="name of the security group"
    type = string
    default = "security_group"
  
}
variable "aws_security_group_description" {
    description = "allsecurity acces allow"
    type = string
    default = "secure to allow the ports"
  
}
variable "cidr_blocks" {
    description = "here i need to allow what are the areas is working"
    type = list(string)
    default = ["0.0.0.0/0"]
  
}

variable "ami" {
    description = "current myec2 server ami image"
    type = string
    default = "ami-01a00762f46d584a1"
      
}
variable "name_servers" {
    description = "my current web applaication servers "
    type = list(string)
    default = [ "webserver","dbserver","docker-server" ]
  
}