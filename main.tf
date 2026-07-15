resource "aws_security_group" "aws_sg" {
    name = var.aws_security_group
    description = var.aws_security_group_description

    ingress {
        description="SSH Access"
        from_port = 22
        to_port = 22
        protocol = "tcp"
        cidr_blocks = var.cidr_blocks
    }
    
    ingress {
        description = "HTTP Acess"
        from_port = 80
        to_port = 80
        protocol = "tcp"
        cidr_blocks = var.cidr_blocks


    }

    ingress {
        description = "HTTPS Access"
        from_port = 443
        to_port = 443
        protocol = "tcp"
        cidr_blocks = var.cidr_blocks
    }

    egress {
        from_port = 0
        to_port = 0
        protocol = 0
        cidr_blocks = var.cidr_blocks
    }

  
}



resource "aws_instance" "praveen" {
    count = length(var.name_servers)
    ami = var.ami
    instance_type = var.instance_type
    key_name = var.key_name
    vpc_security_group_ids = [aws_security_group.aws_sg.id]
    
    tags = {
      Name = var.name_servers[count.index]
    }
  
}
