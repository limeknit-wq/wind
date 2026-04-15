# RDS MySQL 인스턴스 (기존 import)
resource "aws_db_instance" "mysql" {
  identifier     = var.rds_identifier
  engine         = "mysql"
  engine_version = "8.4.7"
  instance_class = var.rds_instance_class

  allocated_storage = var.rds_allocated_storage
  storage_type      = "gp3"
  storage_encrypted = true

  username = var.rds_username
  password = var.rds_password

  db_subnet_group_name   = "beta-rds-public-subnet-group"
  vpc_security_group_ids = [aws_security_group.rds.id]
  publicly_accessible    = true
  skip_final_snapshot    = true
  copy_tags_to_snapshot  = true

  tags = {
    Name = "${var.project_name}-rds"
  }

  lifecycle {
    ignore_changes = [password, engine_version]
  }
}

# RDS MSSQL 인스턴스 (기존 import)
resource "aws_db_instance" "mssql" {
  identifier     = var.mssql_rds_identifier
  engine         = "sqlserver-se"
  engine_version = "16.00.4245.2.v1"
  instance_class = var.mssql_rds_instance_class

  allocated_storage = var.mssql_rds_allocated_storage
  storage_type      = "gp3"
  storage_encrypted = true

  username = var.mssql_rds_username
  password = var.mssql_rds_password

  license_model = "license-included"

  db_subnet_group_name   = "beta-rds-public-subnet-group"
  vpc_security_group_ids = [aws_security_group.mssql_rds.id]
  publicly_accessible    = true
  skip_final_snapshot    = true
  copy_tags_to_snapshot  = true

  option_group_name = "mssql-backup-restore-og"

  tags = {
    Name = "${var.project_name}-mssql-rds"
  }

  lifecycle {
    ignore_changes = [password, engine_version]
  }
}
