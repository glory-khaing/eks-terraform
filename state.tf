terraform {
  backend "s3" {
    bucket         = "hmk-my-terraform-state"
    key            = "myeks/terraform.tfstate"  # Replace with a unique key for each configuration
    region         = "ap-southeast-1"
    encrypt        = true
    acl            = "private"
    #dynamodb_table = "terraform-lock"  # Use DynamoDB for state locking
  }
}
