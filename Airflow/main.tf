# ─────────────────────────────────────────────
# Security Group for Airflow Server
# ─────────────────────────────────────────────
resource "aws_security_group" "airflow_sg" {
  name        = var.security_group_name
  description = "Security group for Apache Airflow server"

  # SSH
  ingress {
    description = "SSH access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.cidr_blocks
  }

  # Airflow Web UI — port 8080
  ingress {
    description = "Airflow Web UI"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = var.cidr_blocks
  }

  # Allow all outbound
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = var.security_group_name
    Project = "airflow"
  }
}

# ─────────────────────────────────────────────
# EC2 Instance — Airflow Server
# ─────────────────────────────────────────────
resource "aws_instance" "airflow" {
  ami                    = var.ami
  instance_type          = var.instance_type
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.airflow_sg.id]

  root_block_device {
    volume_size           = var.volume_size
    volume_type           = "gp3"
    delete_on_termination = true

    tags = {
      Name = "${var.instance_name}-volume"
    }
  }

  # Install and start Airflow on first boot
  user_data = base64encode(templatefile("${path.module}/scripts/airflow_install.sh", {
    airflow_version = var.airflow_version
  }))

  tags = {
    Name    = var.instance_name
    Project = "airflow"
  }
}
