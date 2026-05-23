# RDS MSSQL 인스턴스
resource "aws_db_instance" "mssql" {
  identifier     = var.mssql_rds_identifier
  engine         = "sqlserver-web"
  engine_version = "16.00.4245.2.v1"
  instance_class = var.mssql_rds_instance_class

  allocated_storage = var.mssql_rds_allocated_storage
  storage_type      = "gp3"
  storage_encrypted = false

  username = var.mssql_rds_username
  password = var.mssql_rds_password

  license_model = "license-included"

  backup_retention_period = 7

  db_subnet_group_name   = aws_db_subnet_group.public.name
  vpc_security_group_ids = [aws_security_group.mssql_rds.id]
  publicly_accessible    = true
  skip_final_snapshot    = true

  option_group_name = "mssql-web-backup-restore-og"

  tags = {
    Name = "${var.project_name}-mssql-rds"
  }

  lifecycle {
    ignore_changes = [password, engine_version]
  }
}
