variable "aws_region" {
  description = "Target AWS deployment region"
  type        = string
  default     = "us-east-1"

  validation {
    condition     = can(regex("^[a-z]{2}-[a-z]+-[0-9]+$", var.aws_region))
    error_message = "AWS region must be a valid region identifier (e.g., us-east-1)."
  }
}

variable "environment" {
  description = "Deployment environment name (dev, staging, production)"
  type        = string
  default     = "production"

  validation {
    condition     = contains(["dev", "staging", "production"], var.environment)
    error_message = "The environment must be one of: dev, staging, production."
  }
}

variable "project_name" {
  description = "Project name prefix used for resource naming and tagging"
  type        = string
  default     = "my-company-app"

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.project_name)) && length(var.project_name) <= 24
    error_message = "Project name must use lowercase alphanumeric characters or hyphens and be at most 24 characters."
  }
}

variable "cost_center" {
  description = "Cost allocation tag identifier"
  type        = string
  default     = "engineering"
}

variable "enable_deletion_protection" {
  description = "Global toggle for database and storage deletion protection"
  type        = bool
  default     = true
}

variable "vpc_cidr" {
  description = "CIDR block for the Virtual Private Cloud"
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "VPC CIDR must be a valid IPv4 CIDR block."
  }
}

variable "public_subnet_cidrs" {
  description = "List of CIDR blocks for public subnets"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "List of CIDR blocks for private subnets"
  type        = list(string)
  default     = ["10.0.101.0/24", "10.0.102.0/24"]
}

variable "enable_dns_support" {
  description = "Enable DNS support for the VPC"
  type        = bool
  default     = true
}

variable "redis_node_type" {
  description = "Compute and memory capacity node type for ElastiCache Redis cluster"
  type        = string
  default     = "cache.t4g.small"
}

variable "waf_rate_limit" {
  description = "Maximum number of requests permitted per 5-minute evaluation period per IP"
  type        = number
  default     = 2000

  validation {
    condition     = var.waf_rate_limit >= 100
    error_message = "WAF rate limit must be at least 100 requests per 5-minute period."
  }
}

variable "custom_domain_name" {
  description = "Custom root domain name for API endpoints and Route 53 zones"
  type        = string
  default     = "example.com"

  validation {
    condition     = can(regex("^[a-z0-9.-]+\\.[a-z]{2,}$", var.custom_domain_name))
    error_message = "Custom domain name must be a valid lowercase domain name."
  }
}

variable "datalake_glacier_transition_days" {
  description = "Days before transitioning raw data lake objects to Glacier storage"
  type        = number
  default     = 90

  validation {
    condition     = var.datalake_glacier_transition_days >= 30
    error_message = "Data lake Glacier transition must be at least 30 days."
  }
}

variable "athena_query_cutoff_gb" {
  description = "Safeguard cutoff limit in gigabytes for Athena query data scanned"
  type        = number
  default     = 10

  validation {
    condition     = var.athena_query_cutoff_gb >= 1
    error_message = "Athena query cutoff limit must be at least 1 GB."
  }
}

variable "enable_flow_logs" {
  description = "Flag to enable VPC flow logs for network traffic auditing"
  type        = bool
  default     = true
}

variable "cognito_user_pool_name" {
  description = "Name override for the Amazon Cognito user pool"
  type        = string
  default     = ""
}

variable "kinesis_shard_count" {
  description = "Number of shards allocated for the Kinesis Data Stream"
  type        = number
  default     = 1

  validation {
    condition     = var.kinesis_shard_count >= 1
    error_message = "Kinesis stream must have at least 1 shard."
  }
}

variable "kinesis_retention_period_hours" {
  description = "Length of time data records are accessible after they are added to the Kinesis stream"
  type        = number
  default     = 24

  validation {
    condition     = var.kinesis_retention_period_hours >= 24 && var.kinesis_retention_period_hours <= 8760
    error_message = "Kinesis retention period must be between 24 and 8760 hours."
  }
}

variable "kms_deletion_window_days" {
  description = "Duration in days after which the key is deleted upon destruction"
  type        = number
  default     = 30

  validation {
    condition     = var.kms_deletion_window_days >= 7 && var.kms_deletion_window_days <= 30
    error_message = "KMS deletion window must be between 7 and 30 days."
  }
}

variable "allowed_countries" {
  description = "List of ISO country codes allowed to access application endpoints"
  type        = list(string)
  default     = ["US", "CA", "GB", "DE", "IN"]
}

variable "rds_storage_type" {
  description = "Storage type allocated for RDS database instances (e.g., gp3, io1)"
  type        = string
  default     = "gp3"

  validation {
    condition     = contains(["gp2", "gp3", "io1", "io2"], var.rds_storage_type)
    error_message = "RDS storage type must be one of: gp2, gp3, io1, io2."
  }
}
