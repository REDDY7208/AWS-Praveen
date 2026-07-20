# ─────────────────────────────────────────────────────────────────
# DATA — fetch default VPC and its subnets
# (API Gateway VPC Link needs subnets + security group)
# ─────────────────────────────────────────────────────────────────
data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# ─────────────────────────────────────────────────────────────────
# NETWORK LOAD BALANCER
# Sits between API Gateway and the K8s worker nodes.
# API Gateway (HTTP API) can only integrate via NLB through VPC Link.
# ─────────────────────────────────────────────────────────────────
resource "aws_lb" "k8s_nlb" {
  name               = var.nlb_name
  internal           = true          # internal — API Gateway reaches it via VPC Link
  load_balancer_type = "network"
  subnets            = data.aws_subnets.default.ids

  enable_deletion_protection = false

  tags = {
    Name    = var.nlb_name
    Project = "kubernetes-cluster"
  }
}

# ── NLB Target Group — points to K8s NodePort 80 ─────────────────
resource "aws_lb_target_group" "k8s_tg" {
  name        = "${var.nlb_name}-tg"
  port        = var.k8s_nodeport       # NodePort where your K8s ingress listens (default 80)
  protocol    = "TCP"
  vpc_id      = data.aws_vpc.default.id
  target_type = "instance"

  health_check {
    protocol            = "TCP"
    port                = var.k8s_nodeport
    healthy_threshold   = 3
    unhealthy_threshold = 3
    interval            = 30
  }

  tags = {
    Name    = "${var.nlb_name}-tg"
    Project = "kubernetes-cluster"
  }
}

# ── Attach worker nodes (index 1 and 2) to the target group ───────
resource "aws_lb_target_group_attachment" "k8s_workers" {
  count            = length(var.instance) - 1          # worker-node1 and worker-node2
  target_group_arn = aws_lb_target_group.k8s_tg.arn
  target_id        = aws_instance.k8[count.index + 1].id  # skip index 0 (master)
  port             = var.k8s_nodeport
}

# ── NLB Listener — forwards port 80 traffic to target group ───────
resource "aws_lb_listener" "k8s_nlb_listener" {
  load_balancer_arn = aws_lb.k8s_nlb.arn
  port              = 80
  protocol          = "TCP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.k8s_tg.arn
  }
}

# ─────────────────────────────────────────────────────────────────
# VPC LINK
# Allows API Gateway (HTTP API v2) to reach the internal NLB
# inside your VPC without exposing it to the public internet.
# ─────────────────────────────────────────────────────────────────
resource "aws_apigatewayv2_vpc_link" "k8s_vpc_link" {
  name               = "${var.api_gateway_name}-vpc-link"
  subnet_ids         = data.aws_subnets.default.ids
  security_group_ids = [aws_security_group.k8s_sg.id]

  tags = {
    Name    = "${var.api_gateway_name}-vpc-link"
    Project = "kubernetes-cluster"
  }
}

# ─────────────────────────────────────────────────────────────────
# API GATEWAY — HTTP API (v2)
# Modern, low-latency, cost-effective API Gateway.
# Cheaper and faster than REST API (v1).
# ─────────────────────────────────────────────────────────────────
resource "aws_apigatewayv2_api" "k8s_api" {
  name          = var.api_gateway_name
  protocol_type = "HTTP"
  description   = "API Gateway for Kubernetes cluster — routes external traffic to K8s worker nodes via NLB"

  cors_configuration {
    allow_origins = ["*"]
    allow_methods = ["GET", "POST", "PUT", "DELETE", "PATCH", "OPTIONS"]
    allow_headers = ["Content-Type", "Authorization", "X-Api-Key"]
    max_age       = 300
  }

  tags = {
    Name    = var.api_gateway_name
    Project = "kubernetes-cluster"
  }
}

# ─────────────────────────────────────────────────────────────────
# INTEGRATION
# Tells API Gateway HOW to reach the backend (NLB via VPC Link).
# ─────────────────────────────────────────────────────────────────
resource "aws_apigatewayv2_integration" "k8s_integration" {
  api_id             = aws_apigatewayv2_api.k8s_api.id
  integration_type   = "HTTP_PROXY"
  integration_method = "ANY"

  # NLB DNS as the backend URL
  integration_uri    = aws_lb_listener.k8s_nlb_listener.arn

  connection_type    = "VPC_LINK"
  connection_id      = aws_apigatewayv2_vpc_link.k8s_vpc_link.id

  # forward original request path and query to backend
  request_parameters = {
    "overwrite:path" = "$request.path"
  }
}

# ─────────────────────────────────────────────────────────────────
# ROUTES
# Define which HTTP methods + paths the API Gateway accepts
# and forwards to the K8s cluster.
# ─────────────────────────────────────────────────────────────────

# Catch-all route — forwards ANY method and ANY path to K8s
resource "aws_apigatewayv2_route" "catch_all" {
  api_id    = aws_apigatewayv2_api.k8s_api.id
  route_key = "ANY /{proxy+}"
  target    = "integrations/${aws_apigatewayv2_integration.k8s_integration.id}"
}

# Root path route
resource "aws_apigatewayv2_route" "root" {
  api_id    = aws_apigatewayv2_api.k8s_api.id
  route_key = "ANY /"
  target    = "integrations/${aws_apigatewayv2_integration.k8s_integration.id}"
}

# ─────────────────────────────────────────────────────────────────
# STAGE
# A stage is a named reference to a deployment of the API.
# "$default" auto-deploys every change — no manual deploy needed.
# ─────────────────────────────────────────────────────────────────
resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.k8s_api.id
  name        = "$default"
  auto_deploy = true

  # Access logging to CloudWatch
  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.api_gw_logs.arn
    format = jsonencode({
      requestId      = "$context.requestId"
      sourceIp       = "$context.identity.sourceIp"
      requestTime    = "$context.requestTime"
      httpMethod     = "$context.httpMethod"
      routeKey       = "$context.routeKey"
      status         = "$context.status"
      responseLength = "$context.responseLength"
      integrationError = "$context.integrationErrorMessage"
    })
  }

  default_route_settings {
    throttling_burst_limit   = 500    # max concurrent requests spike
    throttling_rate_limit    = 1000   # steady-state requests per second
    detailed_metrics_enabled = true
  }

  tags = {
    Name    = "${var.api_gateway_name}-stage"
    Project = "kubernetes-cluster"
  }
}

# ─────────────────────────────────────────────────────────────────
# CLOUDWATCH LOG GROUP — API Gateway access logs
# ─────────────────────────────────────────────────────────────────
resource "aws_cloudwatch_log_group" "api_gw_logs" {
  name              = "/aws/apigateway/${var.api_gateway_name}"
  retention_in_days = 7

  tags = {
    Name    = "${var.api_gateway_name}-logs"
    Project = "kubernetes-cluster"
  }
}
