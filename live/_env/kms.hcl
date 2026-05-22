terraform {
  source = "${get_terragrunt_dir()}/../../../modules//kms"
}

inputs = {
  description     = "KMS key for fiapx encryption (EKS, SQS, S3)"
  deletion_window = 30
}
