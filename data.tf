data "aws_s3_bucket" "tfstate" {
  bucket = "tfstate-lab-platform"
}

data "aws_dynamodb_table" "terraform_locks" {
  name = "tfstate-lab-platform-locks"
}