########################################
# S3 Bucket
########################################
resource "aws_s3_bucket" "this" {
  bucket = var.bucket_name

  tags = {
    Name        = var.bucket_name
    Environment = var.environment
  }
}

########################################
# Disable Block Public Access
# (Required for static website hosting)
########################################
resource "aws_s3_bucket_public_access_block" "public_access" {
  bucket = aws_s3_bucket.this.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

########################################
# Enable Static Website Hosting
########################################
resource "aws_s3_bucket_website_configuration" "website" {
  bucket = aws_s3_bucket.this.id

  index_document {
    suffix = "itrootixwebapp.html"
  }

  error_document {
    key = "error.html"
  }
}

########################################
# Bucket Policy - Public Read (Website)
########################################
resource "aws_s3_bucket_policy" "public_read" {
  bucket = aws_s3_bucket.this.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadForStaticWebsite"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.this.arn}/*"
      }
    ]
  })
}

########################################
# (Optional but Recommended) Versioning
########################################
resource "aws_s3_bucket_versioning" "versioning" {
  bucket = aws_s3_bucket.this.id

  versioning_configuration {
    status = "Enabled"
  }
}

