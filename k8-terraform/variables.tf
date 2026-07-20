variable "instance" {
    description = "aws in that ec2 instance i want to create around one is master node and another two is worker node"
    type = list(string)
    default = [ "master-node","worker-node1","worker-node2" ]  
}

variable "ami" {
    description = "In aws ec2 instance which ami is better that one i am choosing ami"
    type = string
    default = "ami-01a00762f46d584a1"


  
}

variable "instance_type" {
    description = "instance tyoe mean whicch tier i need to choose hear"
    type = string
    default = "c7i-flex.large"
  
}
variable "key_name" {
    description = "secuirity key for login the server"
    type = string
    default = "reddy"
  
}
variable "cicdr_blocks" {
    description = "allow all for these server "
    type = list(string)
    default = [ "0.0.0.0/0" ]  
}

variable "security_group" {
    description = "name of the group"
    type = string
    default = "security_group"
  
}


variable "configure_storage" {
    description = "Root volume storage size in GB for each EC2 node"
    type = number
    default = 50
}

# ─────────────────────────────────────────────
# API Gateway Variables
# ─────────────────────────────────────────────
variable "api_gateway_name" {
  description = "Name of the AWS API Gateway HTTP API"
  type        = string
  default     = "k8s-api-gateway"
}

variable "nlb_name" {
  description = "Name of the Network Load Balancer that sits between API Gateway and K8s nodes"
  type        = string
  default     = "k8s-nlb"
}

variable "k8s_nodeport" {
  description = "NodePort number on worker nodes where K8s ingress controller is listening (default 80 for HTTP ingress)"
  type        = number
  default     = 80
}
