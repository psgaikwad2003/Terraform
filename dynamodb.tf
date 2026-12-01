##############################################################
# dynamodb.tf — Serverless DynamoDB Tables & Monitoring
##############################################################

# Items Primary Table
resource "aws_dynamodb_table" "items_table" {
  name                        = "${var.project_name}-items-table"
  billing_mode                = "PAY_PER_REQUEST"
  table_class                 = "STANDARD"
  hash_key                    = "id"
  deletion_protection_enabled = var.enable_deletion_protection

  attribute {
    name = "id"
    type = "S"
  }

  attribute {
    name = "status"
    type = "S"
  }

  global_secondary_index {
    name            = "StatusIndex"
    hash_key        = "status"
    projection_type = "ALL"
  }

  stream_enabled   = true
  stream_view_type = "NEW_AND_OLD_IMAGES"

  point_in_time_recovery {
    enabled = true
  }

  server_side_encryption {
    enabled     = true
    kms_key_arn = aws_kms_key.database_key.arn
  }

  ttl {
    attribute_name = "expires_at"
    enabled        = true
  }

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-items-table"
  })
}


# Sessions / Cache Table
resource "aws_dynamodb_table" "sessions_table" {
  name                        = "${var.project_name}-sessions-table"
  billing_mode                = "PAY_PER_REQUEST"
  table_class                 = "STANDARD"
  hash_key                    = "session_id"
  deletion_protection_enabled = var.enable_deletion_protection

  attribute {
    name = "session_id"
    type = "S"
  }

  ttl {
    attribute_name = "expires_at"
    enabled        = true
  }

  point_in_time_recovery {
    enabled = true
  }

  server_side_encryption {
    enabled     = true
    kms_key_arn = aws_kms_key.database_key.arn
  }

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-sessions-table"
  })
}

# CloudWatch Alarms for DynamoDB
resource "aws_cloudwatch_metric_alarm" "dynamodb_throttled_requests" {
  alarm_name          = "${var.project_name}-dynamodb-throttled-requests"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "ThrottledRequests"
  namespace           = "AWS/DynamoDB"
  period              = 60
  statistic           = "Sum"
  threshold           = 10
  alarm_description   = "DynamoDB throttled requests exceeded threshold"
  treat_missing_data  = "notBreaching"

  dimensions = {
    TableName = aws_dynamodb_table.items_table.name
  }

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-dynamodb-throttled-alarm"
  })
}

resource "aws_cloudwatch_metric_alarm" "dynamodb_system_errors" {
  alarm_name          = "${var.project_name}-dynamodb-system-errors"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "SystemErrors"
  namespace           = "AWS/DynamoDB"
  period              = 60
  statistic           = "Sum"
  threshold           = 1
  alarm_description   = "DynamoDB system errors detected"
  treat_missing_data  = "notBreaching"

  dimensions = {
    TableName = aws_dynamodb_table.items_table.name
  }

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-dynamodb-errors-alarm"
  })
}

# Outputs
output "dynamodb_items_table_name" {
  description = "Name of the DynamoDB items table"
  value       = aws_dynamodb_table.items_table.name
}

output "dynamodb_items_table_arn" {
  description = "ARN of the DynamoDB items table"
  value       = aws_dynamodb_table.items_table.arn
}

output "dynamodb_sessions_table_name" {
  description = "Name of the DynamoDB sessions table"
  value       = aws_dynamodb_table.sessions_table.name
}

output "dynamodb_sessions_table_arn" {
  description = "ARN of the DynamoDB sessions table"
  value       = aws_dynamodb_table.sessions_table.arn
}

output "dynamodb_items_table_stream_arn" {
  description = "ARN of the DynamoDB items table event stream"
  value       = aws_dynamodb_table.items_table.stream_arn
}

