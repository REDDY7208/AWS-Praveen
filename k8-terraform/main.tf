# ─────────────────────────────────────────────
# Security Group for Kubernetes Cluster
# ─────────────────────────────────────────────
resource "aws_security_group" "k8s_sg" {
  name        = var.security_group
  description = "Security group for Kubernetes cluster - master and worker nodes"

  # ── SSH ──────────────────────────────────────
  ingress {
    description = "SSH access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.cicdr_blocks
  }

  # ── Kubernetes API Server (Master only, but allowed on all) ──
  ingress {
    description = "Kubernetes API Server"
    from_port   = 6443
    to_port     = 6443
    protocol    = "tcp"
    cidr_blocks = var.cicdr_blocks
  }

  # ── etcd Server Client API (Master nodes) ────
  ingress {
    description = "etcd server client API"
    from_port   = 2379
    to_port     = 2380
    protocol    = "tcp"
    cidr_blocks = var.cicdr_blocks
  }

  # ── Kubelet API ──────────────────────────────
  ingress {
    description = "Kubelet API"
    from_port   = 10250
    to_port     = 10250
    protocol    = "tcp"
    cidr_blocks = var.cicdr_blocks
  }

  # ── kube-scheduler ───────────────────────────
  ingress {
    description = "Kube Scheduler"
    from_port   = 10259
    to_port     = 10259
    protocol    = "tcp"
    cidr_blocks = var.cicdr_blocks
  }

  # ── kube-controller-manager ──────────────────
  ingress {
    description = "Kube Controller Manager"
    from_port   = 10257
    to_port     = 10257
    protocol    = "tcp"
    cidr_blocks = var.cicdr_blocks
  }

  # ── NodePort Services (Worker nodes) ─────────
  ingress {
    description = "NodePort Services range"
    from_port   = 30000
    to_port     = 32767
    protocol    = "tcp"
    cidr_blocks = var.cicdr_blocks
  }

  # ── Flannel / Weave CNI overlay network ──────
  ingress {
    description = "Flannel VXLAN overlay network"
    from_port   = 8472
    to_port     = 8472
    protocol    = "udp"
    cidr_blocks = var.cicdr_blocks
  }

  # ── Calico CNI (BGP) ─────────────────────────
  ingress {
    description = "Calico BGP networking"
    from_port   = 179
    to_port     = 179
    protocol    = "tcp"
    cidr_blocks = var.cicdr_blocks
  }

  # ── kube-proxy ───────────────────────────────
  ingress {
    description = "Kube Proxy"
    from_port   = 10256
    to_port     = 10256
    protocol    = "tcp"
    cidr_blocks = var.cicdr_blocks
  }

  # ── CoreDNS ──────────────────────────────────
  ingress {
    description = "CoreDNS TCP"
    from_port   = 53
    to_port     = 53
    protocol    = "tcp"
    cidr_blocks = var.cicdr_blocks
  }

  ingress {
    description = "CoreDNS UDP"
    from_port   = 53
    to_port     = 53
    protocol    = "udp"
    cidr_blocks = var.cicdr_blocks
  }

  # ── HTTP / HTTPS (for ingress controllers) ───
  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = var.cicdr_blocks
  }

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = var.cicdr_blocks
  }

  # ── Allow all outbound traffic ────────────────
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = var.security_group
    Project = "kubernetes-cluster"
  }
}

# ─────────────────────────────────────────────
# EC2 Instances — Master + Worker Nodes
# ─────────────────────────────────────────────
resource "aws_instance" "k8" {
  count                  = length(var.instance)
  ami                    = var.ami
  instance_type          = var.instance_type
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.k8s_sg.id]

  # 50 GB root volume for each node
  root_block_device {
    volume_size           = var.configure_storage
    volume_type           = "gp3"
    delete_on_termination = true

    tags = {
      Name = "${var.instance[count.index]}-root-volume"
    }
  }

  tags = {
    Name    = var.instance[count.index]
    Role    = count.index == 0 ? "master" : "worker"
    Project = "kubernetes-cluster"
  }
}
