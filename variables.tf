variable "region" {
  description = "AWS region. Mumbai keeps latency low for India."
  type        = string
  default     = "ap-south-1"
}

variable "instance_type" {
  description = "t4g.small (2 GB, arm64) is the smallest that runs Postgres + Neo4j + API + web. t3.micro (free tier, 1 GB) will run out of memory."
  type        = string
  default     = "t4g.small"
}

variable "ami_arch" {
  description = "arm64 for t4g, x86_64 for t3. Must match the instance type and the images you build."
  type        = string
  default     = "arm64"
}

variable "root_volume_gb" {
  type    = number
  default = 30
}

variable "acme_email" {
  description = "Email Let's Encrypt uses for certificate notices."
  type        = string
}
