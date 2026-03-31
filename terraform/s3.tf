# S3 버킷 - 미디어 파일 (기존 import)
resource "aws_s3_bucket" "media" {
  bucket = "megalife-beta-media"

  tags = {
    Name = "megalife-beta-media"
  }
}

# S3 버킷 - CodeDeploy 배포 (기존 import)
resource "aws_s3_bucket" "deploy" {
  bucket = "megalife-beta-deploy"

  tags = {
    Name = "megalife-beta-deploy"
  }
}
