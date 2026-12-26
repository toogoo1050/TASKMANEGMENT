resource "aws_instance" "backend" {
  ami                    = "ami-0c479a4e701d21a0c" # Amazon Linux 2023 (ap-southeast-2)
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.public_a.id
  vpc_security_group_ids = [aws_security_group.ec2.id]
  key_name               = var.ec2_key_pair_name

  user_data = <<-EOF
    #!/bin/bash
    dnf update -y
    dnf install -y java-21-amazon-corretto
    mkdir -p /opt/app
  EOF

  tags = { Name = "${var.project_name}-backend" }
}
