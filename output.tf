##############################################################
# output.tf — Primary Infrastructure Stack Outputs
##############################################################

# Core Environment Identifiers
output "deployment_environment" {
  description = "The active deployment environment"
  value       = var.environment
}

output "deployment_project_name" {
  description = "The project name prefix"
  value       = var.project_name
}

# Networking
output "vpc_id" {
  description = "ID of the core VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "List of IDs of public subnets"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "List of IDs of private subnets"
  value       = aws_subnet.private[*].id
}

# Security Groups
output "alb_security_group_id" {
  description = "Security Group ID assigned to Application Load Balancer"
  value       = aws_security_group.alb_sg.id
}

output "web_tier_security_group_id" {
  description = "Security Group ID assigned to web tier compute resources"
  value       = aws_security_group.web_sg.id
}

output "redis_tier_security_group_id" {
  description = "Security Group ID assigned to ElastiCache Redis cluster"
  value       = aws_security_group.redis_sg.id
}

# Entrypoint Endpoints
output "cloudfront_endpoint" {
  description = "Domain name for CloudFront CDN distribution"
  value       = aws_cloudfront_distribution.main_cdn.domain_name
}

output "api_gateway_endpoint" {
  description = "Public invoke URL for API Gateway"
  value       = aws_api_gateway_stage.prod_stage.invoke_url
}

output "ec2_alb_dns" {
  description = "DNS name of the EC2 fleet Application Load Balancer"
  value       = aws_lb.main.dns_name
}

output "ecs_alb_dns" {
  description = "DNS name of the ECS Fargate Application Load Balancer"
  value       = aws_lb.ecs_alb.dns_name
}

output "rds_endpoint" {
  description = "Endpoint of the primary RDS PostgreSQL database"
  value       = aws_db_instance.primary.endpoint
}

# KMS Encryption
output "kms_storage_key_arn" {
  description = "ARN of the customer managed key for storage encryption"
  value       = aws_kms_key.storage_key.arn
}

output "kms_database_key_arn" {
  description = "ARN of the customer managed key for database encryption"
  value       = aws_kms_key.database_key.arn
}

output "kms_storage_alias_name" {
  description = "Alias name for the storage encryption key"
  value       = aws_kms_alias.storage_key_alias.name
}

output "kms_database_alias_name" {
  description = "Alias name for the database encryption key"
  value       = aws_kms_alias.database_key_alias.name
}

# Caching & Persistent Storage
output "elasticache_redis_endpoint" {
  description = "Primary endpoint address for the ElastiCache Redis cluster"
  value       = aws_elasticache_replication_group.redis_cluster.primary_endpoint_address
}

output "efs_file_system_id" {
  description = "ID of the shared multi-AZ Elastic File System"
  value       = aws_efs_file_system.main.id
}

# Messaging & Event-Driven Architecture
output "sqs_tasks_queue_url" {
  description = "URL of the primary SQS asynchronous tasks queue"
  value       = aws_sqs_queue.app_queue.id
}

output "sqs_orders_fifo_queue_url" {
  description = "URL of the transactional FIFO orders queue"
  value       = aws_sqs_queue.orders_fifo_queue.id
}

output "sns_notifications_topic_arn" {
  description = "ARN of the SNS event notification topic"
  value       = aws_sns_topic.notifications.arn
}

output "eventbridge_bus_arn" {
  description = "ARN of the custom application EventBridge bus"
  value       = aws_cloudwatch_event_bus.app_bus.arn
}

# Security, WAF & Governance
output "waf_web_acl_arn" {
  description = "ARN of the AWS WAFv2 regional Web ACL"
  value       = aws_wafv2_web_acl.regional_acl.arn
}

output "backup_vault_arn" {
  description = "ARN of the central AWS Backup vault"
  value       = aws_backup_vault.main.arn
}

output "cloudtrail_arn" {
  description = "ARN of the multi-region CloudTrail audit trail"
  value       = aws_cloudtrail.main.arn
}

output "cloudwatch_operations_dashboard_name" {
  description = "Name of the central CloudWatch operations dashboard"
  value       = aws_cloudwatch_dashboard.main.dashboard_name
}

output "ssm_maintenance_window_name" {
  description = "Name of the Systems Manager weekly maintenance window"
  value       = aws_ssm_maintenance_window.weekly_patching.name
}

output "lambda_execution_role_arn" {
  description = "ARN of the IAM role assumed by serverless Lambda functions"
  value       = aws_iam_role.lambda_exec_role.arn
}

output "backup_production_plan_id" {
  description = "ID of the production AWS Backup plan"
  value       = aws_backup_plan.production_plan.id
}

# Workflow Orchestration & Analytics
output "step_functions_state_machine_arn" {
  description = "ARN of the order processing Step Functions state machine"
  value       = aws_sfn_state_machine.order_workflow.arn
}

output "athena_workgroup_name" {
  description = "Name of the Athena interactive query workgroup"
  value       = aws_athena_workgroup.analytics_workgroup.name
}

output "athena_workgroup_arn" {
  description = "ARN of the Athena interactive query workgroup"
  value       = aws_athena_workgroup.analytics_workgroup.arn
}

output "glue_catalog_database_name" {
  description = "Name of the central Glue Data Catalog database"
  value       = aws_glue_catalog_database.analytics_db.name
}

# User Authentication & Identity (Cognito)
output "cognito_user_pool_id" {
  description = "ID of the Amazon Cognito user pool"
  value       = aws_cognito_user_pool.main.id
}

output "cognito_user_pool_arn" {
  description = "ARN of the Amazon Cognito user pool"
  value       = aws_cognito_user_pool.main.arn
}

output "cognito_user_pool_client_id" {
  description = "Client ID of the Cognito user pool application client"
  value       = aws_cognito_user_pool_client.app_client.id
}

output "cognito_user_pool_domain" {
  description = "Domain prefix for the Cognito hosted UI authentication endpoint"
  value       = aws_cognito_user_pool_domain.auth_domain.domain
}

output "cognito_identity_pool_id" {
  description = "ID of the Cognito federated identity pool"
  value       = aws_cognito_identity_pool.main.id
}

# Real-Time Data Streaming & Ingestion (Kinesis)
output "kinesis_stream_name" {
  description = "Name of the central Kinesis real-time events data stream"
  value       = aws_kinesis_stream.events_stream.name
}

output "kinesis_stream_arn" {
  description = "ARN of the central Kinesis real-time events data stream"
  value       = aws_kinesis_stream.events_stream.arn
}

output "kinesis_firehose_delivery_stream_name" {
  description = "Name of the Kinesis Firehose delivery stream feeding the Data Lake"
  value       = aws_kinesis_firehose_delivery_stream.events_delivery.name
}

output "kinesis_firehose_delivery_stream_arn" {
  description = "ARN of the Kinesis Firehose delivery stream feeding the Data Lake"
  value       = aws_kinesis_firehose_delivery_stream.events_delivery.arn
}

# Networking & Service Discovery Endpoints
output "s3_vpc_gateway_endpoint_id" {
  description = "ID of the S3 VPC Gateway Endpoint"
  value       = aws_vpc_endpoint.s3_endpoint.id
}

output "route53_private_zone_id" {
  description = "ID of the internal Route 53 private hosted zone"
  value       = aws_route53_zone.internal.zone_id
}

# Continuous Delivery Pipeline
output "cicd_codepipeline_arn" {
  description = "ARN of the application CI/CD CodePipeline"
  value       = aws_codepipeline.app_pipeline.arn
}

# Change Data Capture Streaming
output "dynamodb_items_stream_arn" {
  description = "ARN of the DynamoDB items table CDC event stream"
  value       = aws_dynamodb_table.items_table.stream_arn
}

# Audit Logging & WAF Filtering
output "vpc_flow_logs_group_arn" {
  description = "ARN of the encrypted VPC Flow Logs CloudWatch log group"
  value       = aws_cloudwatch_log_group.vpc_flow_logs.arn
}

output "waf_blocked_ip_set_arn" {
  description = "ARN of the regional WAFv2 blocked IP set"
  value       = aws_wafv2_ip_set.blocked_ips.arn
}

output "kms_rds_key_arn" {
  description = "ARN of the dedicated KMS key used for RDS encryption"
  value       = aws_kms_key.rds.arn
}

output "efs_access_point_arn" {
  description = "ARN of the EFS application data access point"
  value       = aws_efs_access_point.app_data.arn
}

output "app_logs_group_arn" {
  description = "ARN of the encrypted application CloudWatch log group"
  value       = aws_cloudwatch_log_group.app.arn
}

output "route53_health_check_id" {
  description = "ID of the Route 53 application health check"
  value       = aws_route53_health_check.app_health.id
}

output "ssm_patch_window_id" {
  description = "ID of the weekly Systems Manager patching maintenance window"
  value       = aws_ssm_maintenance_window.weekly_patching.id
}

output "glue_crawler_name" {
  description = "Name of the AWS Glue data lake schema crawler"
  value       = aws_glue_crawler.data_crawler.name
}

output "aws_config_recorder_id" {
  description = "ID of the AWS Config configuration recorder"
  value       = aws_config_configuration_recorder.main.id
}