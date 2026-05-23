# EC2 인스턴스 - On-Demand t3.large (메인 서버, 직접 배포용)
resource "aws_instance" "app_v2" {
  ami                         = var.ec2_ami
  instance_type               = "t3.large"
  key_name                    = var.ec2_key_name
  subnet_id                   = aws_subnet.public_2a.id
  vpc_security_group_ids      = [aws_security_group.ec2_public.id]
  iam_instance_profile        = aws_iam_instance_profile.ec2.name
  associate_public_ip_address = true

  user_data = base64encode(<<-EOF
    #!/bin/bash
    yum update -y
    yum install -y java-17-amazon-corretto
    EOF
  )

  tags = {
    Name = "${var.project_name}-ec2-v2"
  }

  lifecycle {
    ignore_changes = [ami, user_data]
  }
}
