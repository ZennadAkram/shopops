terraform {
  backend "s3" {
    bucket         = "shopops-tfstate-363827762962-2026"
    key            = "shopops/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "shopops-terraform-locks"
  }
}
