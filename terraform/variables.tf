variable "aws_region" {
  description = "AWS region for deployment"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Prefix for resource names"
  type        = string
  default     = "techfest"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "instance_type" {
  description = "EC2 instance type (free-tier size)"
  type        = string
  default     = "t3.micro"

  validation {
    condition     = contains(["t2.micro", "t3.micro"], var.instance_type)
    error_message = "instance_type must be t2.micro or t3.micro."
  }
}

variable "server_count" {
  description = "Number of web servers"
  type        = number
  default     = 2

  validation {
    condition     = var.server_count >= 2 && var.server_count <= 4
    error_message = "server_count must be between 2 and 4."
  }
}

variable "my_ip" {
  description = "Your public IP in /32 form, used for SSH"
  type        = string

  validation {
    condition     = can(cidrhost(var.my_ip, 0)) && endswith(var.my_ip, "/32")
    error_message = "my_ip must look like 203.0.113.5/32."
  }
}

variable "key_name" {
  description = "Existing AWS EC2 key pair name"
  type        = string
}

variable "extra_ssh_ips" {
  description = "Other public IPs (/32) used by my internet connection"
  type        = list(string)
  default     = []
}
