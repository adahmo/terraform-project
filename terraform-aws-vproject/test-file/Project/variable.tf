variable "vpc_cidr" {
  description = "The CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "pub_subnet1_cidr" {
  description = "The CIDR block for the first public subnet."
  type        = string
  default     = "10.0.1.0/24"
  
}

variable "pub_subnet2_cidr" {
  description = "The CIDR block for the second public subnet."
  type        = string
  default     = "10.0.2.0/24"

}

variable "priv_subnet1_cidr" {
  description = "The CIDR block for the first private subnet."
  type        = string
  default     = "10.0.3.0/24"

}

variable "priv_subnet2_cidr" {
  description = "The CIDR block for the second private subnet."
  type        = string
  default     = "10.0.4.0/24"

}

# Common tags applied to all resources
variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {
    Environment = "dev"
    ManagedBy   = "Terraform"
    Project     = "VPC-Setup"
  }
}

# Resource-specific tags (Name tags)
variable "resource_tags" {
  description = "Name tags for each resource"
  type        = map(string)
  default     = {
    vpc          = "main_vpc"
    pub_subnet1  = "pub_subnet1"
    pub_subnet2  = "pub_subnet2"
    priv_subnet1 = "priv_subnet1"
    priv_subnet2 = "priv_subnet2"
    igw          = "main_igw"
    public_rt    = "public_rt"
  }
}