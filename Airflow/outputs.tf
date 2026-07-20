# ─────────────────────────────────────────────
# Outputs — Airflow Server
# ─────────────────────────────────────────────

output "instance_id" {
  description = "EC2 instance ID of the Airflow server"
  value       = aws_instance.airflow.id
}

output "public_ip" {
  description = "Public IP of the Airflow server"
  value       = aws_instance.airflow.public_ip
}

output "private_ip" {
  description = "Private IP of the Airflow server"
  value       = aws_instance.airflow.private_ip
}

output "airflow_ui_url" {
  description = "Airflow Web UI URL — open this in your browser (wait ~3 mins after apply)"
  value       = "http://${aws_instance.airflow.public_ip}:8080"
}

output "ssh_command" {
  description = "SSH command to connect to the Airflow server"
  value       = "ssh -i ${var.key_name}.pem ubuntu@${aws_instance.airflow.public_ip}"
}

output "airflow_credentials" {
  description = "Default Airflow login credentials"
  value       = "Username: admin  |  Password: admin123"
}
