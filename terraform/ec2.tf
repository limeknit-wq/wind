# EC2 인스턴스 - On-Demand (기존 import, 2a 서브넷) - 타겟그룹에서 제외됨
resource "aws_instance" "app" {
  ami                    = var.ec2_ami
  instance_type          = var.ec2_instance_type
  key_name               = var.ec2_key_name
  subnet_id              = var.ec2_subnet_id
  vpc_security_group_ids = [aws_security_group.ec2_public.id]
  iam_instance_profile   = aws_iam_instance_profile.ec2.name

  tags = {
    Name = "${var.project_name}-ec2-2a"
  }

  lifecycle {
    ignore_changes = [ami, user_data]
  }
}

# EC2 인스턴스 - On-Demand t3.medium (신규, 퍼블릭 IP, 직접 배포용)
resource "aws_instance" "app_v2" {
  ami                         = var.ec2_ami
  instance_type               = "t3.medium"
  key_name                    = var.ec2_key_name
  subnet_id                   = var.ec2_subnet_id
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

# EC2 스팟 인스턴스 (2c 서브넷, 저렴한 여유 용량 활용)
resource "aws_spot_instance_request" "app_spot" {
  ami                    = var.ec2_ami
  instance_type          = var.ec2_instance_type
  key_name               = var.ec2_key_name
  subnet_id                   = var.public_subnet_ids[1] # 2c 서브넷
  vpc_security_group_ids      = [aws_security_group.ec2_public.id]
  iam_instance_profile        = aws_iam_instance_profile.ec2.name
  associate_public_ip_address = true

  # 스팟 설정
  spot_type                      = "persistent"
  instance_interruption_behavior = "stop"
  wait_for_fulfillment           = true

  user_data = base64encode(<<-EOF
    #!/bin/bash
    yum update -y
    yum install -y java-17-amazon-corretto ruby wget

    # CodeDeploy Agent 설치
    cd /home/ec2-user
    wget https://aws-codedeploy-ap-northeast-2.s3.ap-northeast-2.amazonaws.com/latest/install
    chmod +x ./install
    ./install auto
    systemctl start codedeploy-agent
    systemctl enable codedeploy-agent
    EOF
  )

  tags = {
    Name = "${var.project_name}-spot-request"
  }

  lifecycle {
    ignore_changes = [ami, user_data]
  }
}

# 스팟 인스턴스에 태그 전파 (CodeDeploy가 태그로 인스턴스를 찾기 때문에 필수)
resource "aws_ec2_tag" "spot_name" {
  resource_id = aws_spot_instance_request.app_spot.spot_instance_id
  key         = "Name"
  value       = "${var.project_name}-ec2-2c"
}
