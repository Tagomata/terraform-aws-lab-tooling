terraform {
  backend "s3" {
    bucket         = "tfstate-lab-platform"
    key            = "tooling/terraform.tfstate"
    region         = "us-east-2"
    dynamodb_table = "tfstate-lab-platform-locks"
    encrypt        = true
  }
}