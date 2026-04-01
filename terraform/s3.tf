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

# S3 버킷 - 프론트엔드 호스팅
resource "aws_s3_bucket" "front" {
  bucket = "megalife-beta-front"

  tags = {
    Name = "megalife-beta-front"
  }
}

# CloudFront OAC가 S3에 접근할 수 있도록 버킷 정책
resource "aws_s3_bucket_policy" "front" {
  bucket = aws_s3_bucket.front.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowCloudFrontOAC"
        Effect = "Allow"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Action   = "s3:GetObject"
        Resource = "${aws_s3_bucket.front.arn}/*"
        Condition = {
          StringEquals = {
            "AWS:SourceArn" = aws_cloudfront_distribution.front.arn
          }
        }
      }
    ]
  })
}
