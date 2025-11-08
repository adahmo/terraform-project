# Backend Configuration for S3 State Storage with DynamoDB Locking
# IMPORTANT: Run terraform apply once WITHOUT this backend block first
# to create the S3 buckets and DynamoDB table, then uncomment this block and run:
# terraform init -migrate-state

# terraform {
#   backend "s3" {
#     bucket         = "mycompany-terraform-2-lic9gw18"  # Use the 2nd bucket from module.s3 output
#     key            = "terraform/state.tfstate"
#     region         = "us-west-2"
#     encrypt        = true
#     dynamodb_table = "terraform-state-lock"     # DynamoDB table for state locking
#   }
# }
