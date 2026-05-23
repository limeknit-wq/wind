# =============================================================================
# Elastic IP
# =============================================================================

# EC2 메인 서버용 고정 IP
import {
  to = aws_eip.ec2_v2
  id = "eipalloc-02cf527abf16b7f24"
}

resource "aws_eip" "ec2_v2" {
  domain = "vpc"

  tags = {
    Name = "${var.project_name}-ec2-v2-eip"
  }
}

import {
  to = aws_eip_association.ec2_v2
  id = "eipassoc-05c4e20d5bb98a99e"
}

resource "aws_eip_association" "ec2_v2" {
  instance_id   = aws_instance.app_v2.id
  allocation_id = aws_eip.ec2_v2.id
}

# =============================================================================
# 미관리 Elastic IP (참고용, Terraform 관리 대상 아님)
# =============================================================================
# - 13.209.196.47  (eipalloc-095874510627db1fc) → ALB ENI (서비스 관리)
# - 3.39.26.245    (eipalloc-06774a3c1cf22e1c6) → ALB ENI (서비스 관리)
# - 43.201.216.86  (eipalloc-099457595d1301891) → RDS ENI (서비스 관리)
# - 13.209.130.105 (eipalloc-099de10ee74c6d72a) → 미연결 (월 ~$3.60 낭비, 삭제 권장)
