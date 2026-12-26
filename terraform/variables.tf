variable "aws_region" {
  description = "AWSリージョン"
  default     = "ap-southeast-2"
}

variable "aws_profile" {
  description = "AWS CLIプロファイル名"
  default     = "raisetech"
}

variable "project_name" {
  description = "プロジェクト名（リソース名のPrefix）"
  default     = "taskmanagement"
}

variable "db_password" {
  description = "PostgreSQL のパスワード"
  type        = string
  sensitive   = true
}

variable "my_ip" {
  description = "自分のIPアドレス（EC2へのSSH許可用）"
  type        = string
}

variable "ec2_key_pair_name" {
  description = "EC2 に SSH するためのキーペア名"
  type        = string
}
