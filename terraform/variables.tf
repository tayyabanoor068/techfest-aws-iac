variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "ap-south-1"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_1_cidr" {
  type    = string
  default = "10.0.1.0/24"
}

variable "public_subnet_2_cidr" {
  type    = string
  default = "10.0.2.0/24"
}

variable "instance_type" {
  description = "EC2 instance type (Free Tier eligible)"
  type        = string
  default     = "t3.micro"
}

variable "server_count" {
  description = "Number of EC2 web servers to deploy (minimum 2 for high availability)"
  type        = number
  default     = 2

  validation {
    condition     = var.server_count >= 2
    error_message = "server_count must be at least 2 for high availability behind the load balancer."
  }
}
