variable "cidr_block" {
  description = "The CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "bucket_name" {
  description = "The name of the S3 bucket (must be globally unique)"
  type        = string
  default     = "my-unique-terraform-bucket-123456" # Change this to a unique name
}
