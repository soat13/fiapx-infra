
resource "random_string" "this" {
  length  = 4
  special = false
  lower   = true
}

resource "aws_s3_bucket" "this" { # NOSONAR - access logging not required for public static-website bucket
  bucket        = "${var.bucket_name}-${random_string.this.result}"
  force_destroy = var.force_destroy

  tags = merge(
    var.tags,
    {
      Name = var.bucket_name
    }
  )
}

resource "aws_s3_bucket_website_configuration" "this" {
  bucket = aws_s3_bucket.this.id

  index_document {
    suffix = var.index_document
  }

  error_document {
    key = var.error_document
  }
}

resource "aws_s3_bucket_public_access_block" "this" { # NOSONAR - public access intentional for static-website hosting
  bucket = aws_s3_bucket.this.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

resource "aws_s3_bucket_policy" "this" {
  bucket = aws_s3_bucket.this.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadGetObject"
        Effect    = "Allow" # NOSONAR - public read is intentional for static-website hosting
        Principal = "*"     # NOSONAR - public read is intentional for static-website hosting
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.this.arn}/*"
      }
    ]
  })

  depends_on = [aws_s3_bucket_public_access_block.this]
}

resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  bucket = aws_s3_bucket.this.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_object" "runtime_config" {
  bucket = aws_s3_bucket.this.id
  key    = "js/core/runtime-config.js"

  content = templatefile("${path.module}/templates/runtime-config.js.tftpl", {
    auth_base_url = var.auth_base_url
    api_base_url  = var.api_base_url
  })
  content_type = "application/javascript"

  etag = md5(templatefile("${path.module}/templates/runtime-config.js.tftpl", {
    auth_base_url = var.auth_base_url
    api_base_url  = var.api_base_url
  }))

  depends_on = [aws_s3_bucket_policy.this]
}
