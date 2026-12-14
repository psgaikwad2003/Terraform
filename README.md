# AWS Infrastructure with Terraform

Production-grade, modular AWS infrastructure provisioned with clean and idiomatic Terraform HCL.

## Architecture Overview

```
                      [ Route 53 DNS / ACM SSL ]
                                   │
                           [ AWS WAFv2 Shield ]
                                   │
                         [ CloudFront CDN ]
                                   │
        ┌──────────────────────────┴──────────────────────────┐
        │                                                     │
        ▼                                                     ▼
 [ API Gateway REST ]                                 [ S3 Assets Bucket ]
        │                                                     │
 [ Lambda Functions ]                                         │
        │                                                     │
   [ DynamoDB ]                                               │
                                                              │
[ VPC Networking (Multi-AZ) ] ────────────────────────────────┴──────────┐
        │                                                                │
        ├─── Public Subnets ───> [ Application Load Balancers ]           │
        │                                   │                            │
        └─── Private Subnets ──> [ EC2 Fleet / ECS Fargate ]             │
                                       │       │       │                 │
              ┌────────────────────────┘       │       └─────────────┐   │
              ▼                                ▼                     ▼   │
     [ RDS PostgreSQL ]               [ ElastiCache Redis ]     [ EFS Mounts ]
              │                                │                     │
              └────────────────────────────────┴─────────────────────┘
                                   │
     [ Auth & Identity: Amazon Cognito User Pool / Client / Identity Pool ]
                                    │
      [ Streaming & Events: Kinesis Streams & Firehose / SQS / SNS / EventBridge ]
                                   │
     [ Governance & Ops: AWS Backup / CloudTrail / AWS Config / SSM / KMS ]
                                   │
     [ Analytics Lake: AWS Glue Catalog / Crawler / Amazon Athena ]
```

## Module Structure

| File | Description |
|---|---|
| `provider.tf` | Terraform requirements and AWS provider default tags |
| `variables.tf` | Centralized root input variables and validation rules |
| `main.tf` | Shared local values and environment data sources |
| `vpc_networking.tf` | Multi-AZ VPC, public/private subnets, NAT Gateway, and Flow Logs |
| `vpc_endpoints.tf` | VPC Interface Endpoints (SSM, Logs) and S3 / DynamoDB Gateway Endpoints |
| `security_groups.tf` | Tiered security groups (ALB, Web, DB, Lambda, EFS, Redis, Bastion) |
| `kms_encryption.tf` | Customer Managed Keys (CMK) with automated rotation for storage and databases |
| `ec2_autoscaling.tf` | Self-healing EC2 Auto Scaling fleet with Launch Template & ALB |
| `ecs_fargate.tf` | ECS Fargate cluster, task definition, and service auto-scaling |
| `rds_database.tf` | PostgreSQL Multi-AZ cluster with read replica and Secrets Manager |
| `elasticache_redis.tf` | ElastiCache Redis replication group with automatic failover and multi-AZ |
| `efs_filesystem.tf` | Elastic File System (EFS) with access points and lifecycle archive policies |
| `s3_storage.tf` | S3 buckets for assets, access logs, and compliance backups |
| `dynamodb.tf` | On-demand DynamoDB tables with Point-in-Time Recovery, TTL, and CDC Streams |
| `cognito_identity.tf` | Amazon Cognito User Pool, app client, hosted UI domain, and federated Identity Pool |
| `kinesis_streaming.tf` | Kinesis Data Stream with KMS encryption and Firehose delivery stream targeting Data Lake S3 |
| `sqs_sns_messaging.tf` | SQS queues with DLQs, FIFO queue, and SNS pub-sub topic integration |
| `eventbridge_events.tf` | Custom EventBridge bus, event replay archive, and multi-target rules |
| `lambda_functions.tf` | Serverless Lambda execution roles, handlers, and log groups |
| `step_functions.tf` | Step Functions state machine orchestrating transactional workflows |
| `api_gateway.tf` | REST API Gateway endpoints, proxy integrations, and stages |
| `route53_dns.tf` | Route 53 private hosted zone, internal DNS records (DB, Redis, EFS), and ACM certificates |
| `cloudfront_cdn.tf` | Global CloudFront CDN with Origin Access Control and security headers |
| `waf_firewall.tf` | AWS WAFv2 regional Web ACL protecting EC2 & ECS ALBs with rate limiting and OWASP rules |
| `backup_recovery.tf` | Centralized AWS Backup vault and plans protecting RDS, EFS, and DynamoDB |
| `cloudtrail_audit.tf` | Multi-region CloudTrail auditing with secure encrypted S3 bucket and CloudWatch logs |
| `aws_config_governance.tf` | AWS Config configuration recorder, delivery channel, and compliance rules (EBS, S3, RDS) |
| `ssm_automation.tf` | Systems Manager parameter store configs and fleet maintenance windows |
| `cicd_pipeline.tf` | Continuous integration and deployment via AWS CodePipeline & CodeBuild |
| `glue_athena_analytics.tf` | Data lake bucket, Glue Data Catalog database, crawler, and Athena workgroup |
| `monitoring_alerts.tf` | CloudWatch alarms, operations dashboard, and AWS budget tracking |
| `secrets_manager.tf` | Secrets Manager secrets and SSM Parameter Store configurations |
| `iam_roles.tf` | Least-privilege IAM roles, developer group, and CIS password policy |
| `output.tf` | Consolidated infrastructure output manifest exposing endpoints and ARNs |

## Quick Start

### Prerequisites
- [Terraform >= 1.5.0](https://www.terraform.io/downloads.html)
- AWS CLI configured with administrator or deployment credentials

### Initialize and Validate
```bash
# Initialize Terraform and download providers
terraform init

# Validate configuration syntax and references
terraform validate

# Format HCL files
terraform fmt
```

### Plan and Deploy
```bash
# Review planned infrastructure changes
terraform plan

# Apply infrastructure deployment
terraform apply
```

## CI/CD & Quality Assurance

- **Makefile Automation**: Standardized targets (`make init`, `make fmt`, `make validate`, `make check`, `make plan`).
- **Hygiene & Validation Scripts**: Cross-platform check scripts (`scripts/check.sh` and `scripts/check.ps1`) for local CI simulation.
- **GitHub Actions Workflows**: Automated Terraform formatting, syntax validation, and Trivy config vulnerability scans on every pull request and push to `main`.
- **Pre-commit Hooks**: Enforces trailing whitespace cleanup, JSON/YAML linting, and automated `terraform fmt` prior to commit creation.
- **Example Variable Configuration**: `terraform.tfvars.example` provides a documented baseline for environment customization.

## Domain Parameterization & Bucket Hardening Updates (14 Dec)

- **Domain & Validation Controls**: Parameterized ACM certificates, CORS origins, and SSM CORS settings with `var.custom_domain_name`, added `CostCenter` to provider `default_tags`, and enforced validation rules for `aws_region`, `project_name`, and `custom_domain_name`.
- **Audit, CI/CD & Data Lake S3 Hardening**: Added lifecycle tiering/expiration and 7-day incomplete multipart upload cleanup across CloudTrail, AWS Config, and CodePipeline artifact buckets, plus `BucketOwnerEnforced` ownership controls and versioning on pipeline and data lake buckets.
- **Observability & Database Polish**: Completed alarm tag coverage and `datapoints_to_alarm` calibration across RDS, ASG, and Lambda alarms, added replica overwrite protection on the RDS master secret, and exposed health check, SSM, Glue, and Config outputs.

## Variable Validation, Tag Coverage & Hardening Updates (10–13 Dec)

- **Comprehensive Input Validations**: Added validation constraints for `vpc_cidr`, `waf_rate_limit`, `kinesis_shard_count`, `kinesis_retention_period_hours`, `datalake_glacier_transition_days`, and `athena_query_cutoff_gb`.
- **RDS & Compute Hardening**: Bound RDS read replica encryption to the dedicated KMS CMK, added target group deregistration delays (`30s`) and strict `200` matchers, and tagged launch template EBS volumes.
- **Identity & Storage Lifecycle**: Enabled Cognito User Pool deletion protection tied to `var.enable_deletion_protection` and added 7-day incomplete multipart upload cleanup on assets and backups S3 buckets.

## Security Encryption, Tagging & Cost Controls Updates (1–9 Dec)

- **End-to-End Log & Bucket Encryption**: Encrypted CloudWatch log groups (App, VPC Flow Logs, ECS, Kinesis Firehose, EventBridge, Step Functions) and audit/pipeline/data-lake S3 buckets with Customer Managed KMS Keys and S3 Bucket Keys.
- **Standardized Resource Tagging**: Propagated `local.common_tags` consistently across VPC networking, security groups, IAM, DynamoDB, EC2/ECS ALBs, API Gateway, S3, and CloudFront.
- **Analytics & Storage Controls**: Wired `datalake_glacier_transition_days` and `athena_query_cutoff_gb` variables, enforced `BucketOwnerEnforced` ownership on backup buckets, and documented safety flags in `terraform.tfvars.example`.

## Parameter Validation & Protection Updates (28–30 Nov)

- **Key Safety & Rotation Controls**: Enforced KMS policy lockout safety checks across database CMKs and standardized configurable deletion windows.
- **Deletion Protection Binding**: Bound primary RDS PostgreSQL and DynamoDB table deletion protection settings to `var.enable_deletion_protection`.
- **Input Validation Rules**: Added explicit validation bounds for `kms_deletion_window_days` and `rds_storage_type` parameters.

## Reliability & Compute Tuning Updates (26–27 Nov)

- **Alarm Sensitivity Calibration**: CloudWatch alarms configured with `datapoints_to_alarm` evaluation windows to mitigate false positive alerts.
- **Serverless Compute Tuning**: Ephemeral scratch disk storage explicitly defined on serverless execution environments.
- **Root Block Cryptography**: EC2 launch templates enforced with customer managed KMS encryption on primary root EBS volumes.

## Governance & Compliance Updates (24 Nov)

- **Root Account Protection**: Continuous AWS Config governance rule enforcing Multi-Factor Authentication (MFA) on root accounts.
- **Log Stream Cryptography**: Multi-region CloudTrail audit log groups encrypted with customer managed CMKs.
- **Orchestration Execution Ordering**: CodePipeline stages explicitly numbered with `run_order` sequences to prevent stage drift.

## Infrastructure Resiliency Updates (23 Nov)

- **Database Performance Tuning**: PostgreSQL configured with 60-second idle transaction timeout to eliminate idle connection lock contention.
- **Data Compression & Efficiency**: API Gateway payload compression enabled for responses exceeding 1 KB, reducing egress latency and bandwidth.
- **Bucket Security Enforcement**: S3 access logging buckets enforced with `BucketOwnerEnforced` ACL-free ownership policies.

## Operational Hardening & Architecture Updates

- **High-Resolution Network Auditing**: VPC Flow Logs configured with 1-minute aggregation intervals for rapid anomaly detection.
- **Resilient Compute Lifecycle**: ECS Fargate services equipped with automated deployment circuit breakers and rollback capabilities.
- **Enterprise Cryptographic Enforcement**: Customer Managed Keys (CMK) configured across DynamoDB tables, Kinesis streams, S3 storage, and RDS.
- **Modern Edge Ingress**: CloudFront CDN updated with HTTP/3 support alongside strict HSTS and Content-Security-Policy headers.
- **Zero-Trust IAM Governance**: CI/CD OIDC roles tuned with 2-hour maximum session lifetimes and least-privilege policies.

## Security & Reliability Highlights
- **Identity & Access Management**: Amazon Cognito User Pool with 12+ char password enforcement, verification emails, and federated identity pools.
- **Perimeter Defense**: AWS WAFv2 Web ACL safeguarding both EC2 fleet and ECS container Application Load Balancers against OWASP Top 10 exploits, DDoS attacks, and GeoMatch geographical filtering with custom JSON block responses.
- **Relational Databases & Storage**: Multi-AZ RDS PostgreSQL with asynchronous read replica, Performance Insights monitoring, automated snapshots, and Secrets Manager credential management.
- **Cost-Optimized VPC Networking**: Dedicated S3 and DynamoDB Gateway VPC endpoints delivering high-throughput internal routing with zero NAT data transfer fees.
- **Comprehensive Stateful Backup**: Centralized AWS Backup schedules safeguarding RDS PostgreSQL, Elastic File Systems (EFS), and DynamoDB tables.
- **Real-Time Data Streaming & CDC**: Encrypted Amazon Kinesis Data Streams and DynamoDB Streams capturing change events and feeding analytical S3 data lakes.
- **Automated Governance**: AWS Config continuous compliance rules enforcing encryption on attached EBS volumes, S3 bucket privacy, and RDS storage encryption.
- **Asynchronous Resiliency**: SQS Dead-Letter Queues (DLQs) with redrive allow policies and EventBridge delivery retry policies isolating poison pills.
- **API Protection & Strict Validation**: REST API Gateway with centralized request body/parameter validation and structured JSON access logging.
- **Internal Service Discovery**: Route 53 private hosted zone managing internal CNAME records for RDS, ElastiCache Redis, and EFS storage mount targets.
- **Observability & Auditing**: Multi-region CloudTrail logging streamed to CloudWatch Logs, alongside CloudWatch alarms and budget tracking on a centralized operations dashboard.

