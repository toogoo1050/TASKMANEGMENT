output "backend_ec2_public_ip" {
  description = "バックエンドEC2のパブリックIP（Spring Boot）"
  value       = aws_instance.backend.public_ip
}

output "frontend_ec2_public_ip" {
  description = "フロントエンドEC2のパブリックIP（Nginx）"
  value       = aws_instance.frontend.public_ip
}

output "backend_ssh_command" {
  description = "バックエンドEC2へのSSHコマンド"
  value       = "ssh -i ~/.ssh/raisetech-key.pem ec2-user@${aws_instance.backend.public_ip}"
}

output "frontend_ssh_command" {
  description = "フロントエンドEC2へのSSHコマンド"
  value       = "ssh -i ~/.ssh/raisetech-key.pem ec2-user@${aws_instance.frontend.public_ip}"
}

output "rds_endpoint" {
  description = "RDSのエンドポイント（バックエンドEC2から接続する）"
  value       = aws_db_instance.postgres.address
}

output "frontend_url" {
  description = "フロントエンドのURL"
  value       = "http://${aws_instance.frontend.public_ip}"
}

output "backend_api_url" {
  description = "バックエンドAPIのURL"
  value       = "http://${aws_instance.backend.public_ip}:8080"
}
