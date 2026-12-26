output "ec2_public_ip" {
  description = "EC2 のパブリック IP"
  value       = aws_instance.backend.public_ip
}

output "ssh_command" {
  description = "EC2 への SSH コマンド"
  value       = "ssh -i ~/.ssh/raisetech-key.pem ec2-user@${aws_instance.backend.public_ip}"
}

output "rds_endpoint" {
  description = "RDS のエンドポイント（EC2から接続する）"
  value       = aws_db_instance.postgres.address
}

output "frontend_url" {
  description = "フロントエンドの URL（EC2 Nginx）"
  value       = "http://${aws_instance.backend.public_ip}"
}
