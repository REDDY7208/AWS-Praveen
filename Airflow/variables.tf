variable "ami" {
  description = "Ubuntu 22.04 AMI for ap-south-1"
  type        = string
  default     = "ami-01a00762f46d584a1"
}

variable "instance_type" {
  description = "Instance type for Airflow server (t3.medium minimum recommended)"
  type        = string
  default     = "t3.medium"
}

variable "key_name" {
  description = "EC2 key pair name for SSH access"
  type        = string
  default     = "reddy"
}

variable "security_group_name" {
  description = "Name of the security group for Airflow server"
  type        = string
  default     = "airflow-sg"
}

variable "cidr_blocks" {
  description = "CIDR blocks allowed to access the server"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "instance_name" {
  description = "Name tag for the Airflow EC2 instance"
  type        = string
  default     = "airflow-server"
}

variable "volume_size" {
  description = "Root volume size in GB"
  type        = number
  default     = 30
}

variable "airflow_version" {
  description = "Apache Airflow version to install"
  type        = string
  default     = "2.9.3"
}
