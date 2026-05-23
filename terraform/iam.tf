# EC2 IAM 역할 (기존 import)
resource "aws_iam_role" "ec2" {
  name        = "${var.project_name}-ec2-role"
  description = "Allows EC2 instances to call AWS services on your behalf."

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

# EC2 인스턴스 프로파일 (기존 import)
resource "aws_iam_instance_profile" "ec2" {
  name = "${var.project_name}-ec2-role"
  role = aws_iam_role.ec2.name
}

# EC2 역할 - 관리형 정책 연결
resource "aws_iam_role_policy_attachment" "ec2_ssm" {
  role       = aws_iam_role.ec2.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy_attachment" "ec2_ecr" {
  role       = aws_iam_role.ec2.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

resource "aws_iam_role_policy_attachment" "ec2_s3" {
  role       = aws_iam_role.ec2.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
}

# EC2 역할 - 인라인 정책 (Parameter Store 읽기)
resource "aws_iam_role_policy" "ec2_parameter_store" {
  name = "MegalifeBetaParameterStoreRead"
  role = aws_iam_role.ec2.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "GetMegalifeParameters"
        Effect = "Allow"
        Action = [
          "ssm:GetParameter",
          "ssm:GetParameters",
          "ssm:GetParametersByPath"
        ]
        Resource = [
          "arn:aws:ssm:${var.aws_region}:235304388437:parameter/megalife/beta",
          "arn:aws:ssm:${var.aws_region}:235304388437:parameter/megalife/beta/*"
        ]
      },
      {
        Sid      = "DecryptParameters"
        Effect   = "Allow"
        Action   = "kms:Decrypt"
        Resource = "*"
        Condition = {
          StringEquals = {
            "kms:ViaService" = "ssm.${var.aws_region}.amazonaws.com"
          }
        }
      }
    ]
  })
}

# CodeDeploy IAM 역할 (기존 import)
resource "aws_iam_role" "codedeploy" {
  name        = "${var.project_name}-codedeploy-role"
  description = "Allows EC2 instances to call AWS services on your behalf."

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "codedeploy.amazonaws.com"
        }
      }
    ]
  })
}

# CodeDeploy 관리형 정책 연결
resource "aws_iam_role_policy_attachment" "codedeploy" {
  role       = aws_iam_role.codedeploy.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSCodeDeployRole"
}

# =============================================================================
# MSSQL 백업/복원 관련 IAM 역할
# =============================================================================

# EC2에서 S3로 MSSQL 복원할 때 사용
resource "aws_iam_role" "ec2_s3_mssql_restore" {
  name = "ec2-s3-mssql-restore-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_instance_profile" "ec2_s3_mssql_restore" {
  name = "ec2-s3-mssql-restore-profile"
  role = aws_iam_role.ec2_s3_mssql_restore.name
}

resource "aws_iam_role_policy_attachment" "ec2_mssql_restore_ssm" {
  role       = aws_iam_role.ec2_s3_mssql_restore.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy_attachment" "ec2_mssql_restore_s3" {
  role       = aws_iam_role.ec2_s3_mssql_restore.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3FullAccess"
}

# RDS에서 S3로 백업할 때 사용
resource "aws_iam_role" "rds_s3_mssql_backup" {
  name = "rds-s3-mssql-backup-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "rds.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "rds_mssql_backup_s3" {
  role       = aws_iam_role.rds_s3_mssql_backup.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3FullAccess"
}

# =============================================================================
# RDS 스케줄러 역할 (EventBridge Scheduler로 RDS 자동 중지/시작)
# =============================================================================

resource "aws_iam_role" "rds_scheduler" {
  name = "megalife-rds-scheduler-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "scheduler.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy" "rds_scheduler_permissions" {
  name = "rds-stop-start-permissions"
  role = aws_iam_role.rds_scheduler.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "rds:StopDBInstance",
          "rds:StartDBInstance",
          "rds:DescribeDBInstances"
        ]
        Resource = "arn:aws:rds:${var.aws_region}:235304388437:db:beta-mssql-rds-public"
      }
    ]
  })
}
