# ─────────────────────────────────────────────
# Outputs — Kubernetes Cluster
# ─────────────────────────────────────────────

# ── All instance IDs ─────────────────────────
output "instance_ids" {
  description = "EC2 instance IDs for all Kubernetes nodes"
  value       = { for i, inst in aws_instance.k8 : var.instance[i] => inst.id }
}

# ── Public IPs ───────────────────────────────
output "public_ips" {
  description = "Public IP addresses of all nodes (use these to SSH)"
  value       = { for i, inst in aws_instance.k8 : var.instance[i] => inst.public_ip }
}

# ── Private IPs ──────────────────────────────
output "private_ips" {
  description = "Private IP addresses of all nodes (used for internal cluster communication)"
  value       = { for i, inst in aws_instance.k8 : var.instance[i] => inst.private_ip }
}

# ── Master node specifically ──────────────────
output "master_public_ip" {
  description = "Public IP of the master node — use this to run kubectl and kubeadm init"
  value       = aws_instance.k8[0].public_ip
}

output "master_private_ip" {
  description = "Private IP of the master node — used by worker nodes to join the cluster"
  value       = aws_instance.k8[0].private_ip
}

# ── Worker nodes specifically ─────────────────
output "worker_public_ips" {
  description = "Public IPs of worker nodes"
  value       = { for i in range(1, length(var.instance)) : var.instance[i] => aws_instance.k8[i].public_ip }
}

output "worker_private_ips" {
  description = "Private IPs of worker nodes — used for pod scheduling"
  value       = { for i in range(1, length(var.instance)) : var.instance[i] => aws_instance.k8[i].private_ip }
}

# ── SSH commands ready to use ─────────────────
output "ssh_commands" {
  description = "Ready-to-use SSH commands for each node"
  value       = { for i, inst in aws_instance.k8 : var.instance[i] => "ssh -i ${var.key_name}.pem ubuntu@${inst.public_ip}" }
}

# ── Security group ID ─────────────────────────
output "security_group_id" {
  description = "Security group ID attached to all nodes"
  value       = aws_security_group.k8s_sg.id
}

# ── Storage info ──────────────────────────────
output "storage_per_node_gb" {
  description = "Root volume size (GB) attached to each node"
  value       = "${var.configure_storage} GB (gp3) per node"
}

# ─────────────────────────────────────────────
# Outputs — API Gateway
# ─────────────────────────────────────────────

# ── API Gateway invoke URL ────────────────────
output "api_gateway_url" {
  description = "Public URL to call your Kubernetes services — use this in your frontend or clients"
  value       = aws_apigatewayv2_api.k8s_api.api_endpoint
}

# ── API Gateway ID ────────────────────────────
output "api_gateway_id" {
  description = "API Gateway ID"
  value       = aws_apigatewayv2_api.k8s_api.id
}

# ── VPC Link ID ───────────────────────────────
output "vpc_link_id" {
  description = "VPC Link ID connecting API Gateway to the internal NLB"
  value       = aws_apigatewayv2_vpc_link.k8s_vpc_link.id
}

# ── NLB DNS name ──────────────────────────────
output "nlb_dns_name" {
  description = "Internal NLB DNS name (API Gateway routes traffic here)"
  value       = aws_lb.k8s_nlb.dns_name
}

# ── NLB ARN ───────────────────────────────────
output "nlb_arn" {
  description = "Network Load Balancer ARN"
  value       = aws_lb.k8s_nlb.arn
}

# ── CloudWatch Log Group ──────────────────────
output "api_gateway_log_group" {
  description = "CloudWatch log group for API Gateway access logs"
  value       = aws_cloudwatch_log_group.api_gw_logs.name
}

# ── Example API call ──────────────────────────
output "example_api_call" {
  description = "Example curl command to test your API Gateway endpoint"
  value       = "curl -X GET ${aws_apigatewayv2_api.k8s_api.api_endpoint}/your-service-path"
}
