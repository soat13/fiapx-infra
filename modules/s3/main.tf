resource "aws_s3_bucket" "this" {
  bucket        = var.bucket_name
  force_destroy = var.force_destroy

  tags = merge(
    var.tags,
    {
      Name = var.bucket_name
    }
  )
}

resource "aws_s3_bucket_notification" "this" {
  count  = var.notification_sqs_arn != null ? 1 : 0
  bucket = aws_s3_bucket.this.id

  dynamic "queue" {
    for_each = length(var.notification_filter_suffixes) > 0 ? var.notification_filter_suffixes : [null]
    content {
      id            = queue.value != null ? "video-uploaded-${trimprefix(queue.value, ".")}" : "video-uploaded"
      queue_arn     = var.notification_sqs_arn
      events        = ["s3:ObjectCreated:*"]
      filter_prefix = var.notification_filter_prefix
      filter_suffix = queue.value
    }
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  bucket = aws_s3_bucket.this.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = var.kms_key_arn != null ? "aws:kms" : "AES256"
      kms_master_key_id = var.kms_key_arn
    }
  }
}

resource "aws_s3_object" "folder" {
  for_each = toset(var.folder_prefixes)

  bucket       = aws_s3_bucket.this.id
  key          = endswith(each.value, "/") ? each.value : "${each.value}/"
  content_type = "application/x-directory"
}

resource "aws_s3_bucket_cors_configuration" "this" {
  count  = length(var.cors_allowed_origins) > 0 ? 1 : 0
  bucket = aws_s3_bucket.this.id

  cors_rule {
    allowed_methods = ["PUT", "GET", "HEAD"]
    allowed_origins = var.cors_allowed_origins
    allowed_headers = ["*"]
    expose_headers  = ["ETag"]
    max_age_seconds = 3000
  }
}

resource "aws_s3_bucket_public_access_block" "this" {
  bucket = aws_s3_bucket.this.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
