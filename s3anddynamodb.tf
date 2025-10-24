#Creating Bucket
resource "aws_s3_bucket" "backend" {
  bucket = var.BUCKET_NAME
  force_destroy = "false"
  region = "us-east-1"


  tags = {
    Name        = "My bucket"
    Environment = "Dev"
  }
}


#Enbaling Bucket Versioning
resource "aws_s3_bucket_versioning" "versioning" {
  bucket = aws_s3_bucket.backend.id

  versioning_configuration {
    status = "Enabled"
  }
}


#Enabling Object lock configuration
resource "aws_s3_bucket_object_lock_configuration" "Object" {
  bucket = aws_s3_bucket.backend.id
  depends_on = [ aws_s3_bucket_versioning.versioning ]

  rule {
    default_retention {
      mode = "COMPLIANCE"
      years = 1
    }
  }
}


#Bucket and Object Ownership
resource "aws_s3_bucket_ownership_controls" "ownership" {
  bucket = aws_s3_bucket.backend.id
  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

#Disabling Block Public Access
resource "aws_s3_bucket_public_access_block" "control" {
  bucket = aws_s3_bucket.backend.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}


#Bucket Acl
resource "aws_s3_bucket_acl" "acl" {
  depends_on = [
    aws_s3_bucket_ownership_controls.ownership,
    aws_s3_bucket_public_access_block.control,
  ]

  bucket = aws_s3_bucket.backend.id
  acl    = "public-read-write"
}



#Creating Dynamodb Table
resource "aws_dynamodb_table" "backendtable" {
  name           = "Forstatefiles"
  billing_mode   = "PROVISIONED"
  read_capacity  = 20
  write_capacity = 20
  hash_key       = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }

   tags = {
    Name        = "dynamodb-table-1"
    Environment = "Test"
  }
}