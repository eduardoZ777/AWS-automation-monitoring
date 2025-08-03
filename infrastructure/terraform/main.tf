provider "aws" {
  region = var.aws_region
}

resource "aws_iam_role" "lambda_exec_role" {
  name = "lambda_monitoring_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = "sts:AssumeRole",
        Effect = "Allow",
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
  tags = {
    Name        = "IAM Role para Funções Lambda de Monitoramento"
    Environment = var.environment
  }
}

resource "aws_iam_role_policy_attachment" "lambda_log_policy" {
  role       = aws_iam_role.lambda_exec_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_policy" "lambda_access_policy" {
  name        = "lambda_monitoring_access_policy"
  description = "Política para acesso ao S3 e DynamoDB pelas funções Lambda"
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect   = "Allow",
        Action   = [
          "s3:GetObject",
          "s3:PutObject"
        ],
        Resource = "${aws_s3_bucket.monitoring_bucket.arn}/*"
      },
      {
        Effect   = "Allow",
        Action   = [
          "dynamodb:PutItem"
        ],
        Resource = "arn:aws:dynamodb:*:*:table/monitoring-data"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_access_policy_attachment" {
  role       = aws_iam_role.lambda_exec_role.name
  policy_arn = aws_iam_policy.lambda_access_policy.arn
}

resource "aws_sns_topic" "billing_alert_topic" {
  name = "aws-billing-alert-topic"
}

resource "aws_sns_topic_subscription" "billing_alert_subscription" {
  topic_arn = aws_sns_topic.billing_alert_topic.arn
  protocol  = "email"
  endpoint  = var.billing_alert_email
}

resource "aws_cloudwatch_metric_alarm" "billing_alarm" {
  alarm_name          = "billing-alarm"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "EstimatedCharges"
  namespace           = "AWS/Billing"
  period              = "21600"
  statistic           = "Maximum"
  threshold           = "10.00"
  alarm_description   = "Alarme para notificar quando os custos da AWS excedem $10."
  alarm_actions       = [aws_sns_topic.billing_alert_topic.arn]
  dimensions = {
    Currency = "USD"
  }
}

resource "aws_cloudwatch_metric_alarm" "ec2_cpu_alarm" {
  alarm_name          = "ec2-cpu-high-utilization"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = "300"
  statistic           = "Average"
  threshold           = var.ec2_cpu_alarm_threshold
  alarm_description   = "Alarme para notificar quando a CPU de uma instância EC2 está alta."
  alarm_actions       = [aws_sns_topic.billing_alert_topic.arn]
  dimensions = {
    InstanceId = var.ec2_instance_id
  }
}

resource "aws_s3_bucket" "monitoring_bucket" {
  bucket = "aws-monitoring-system-bucket"
  acl    = "private"
  tags = {
    Name        = "AWS Monitoring System Bucket"
    Environment = var.environment
  }
}

resource "aws_cloudwatch_log_group" "monitoring_log_group" {
  name              = "/aws/monitoring"
  retention_in_days = 14
}

resource "aws_lambda_function" "data_ingest" {
  function_name = "data_ingest"
  handler       = "main.handler"
  runtime       = "python3.8"
  s3_bucket     = aws_s3_bucket.monitoring_bucket.bucket
  s3_key        = "path/to/data_ingest.zip"
  role          = aws_iam_role.lambda_exec_role.arn
  environment {
    variables = {
      DYNAMODB_TABLE = "monitoring-data"
    }
  }
  tags = {
    Name        = "Data Ingest Lambda"
    Environment = var.environment
  }
}

resource "aws_lambda_function" "data_process" {
  function_name = "data_process"
  handler       = "main.handler"
  runtime       = "python3.8"
  s3_bucket     = aws_s3_bucket.monitoring_bucket.bucket
  s3_key        = "path/to/data_process.zip"
  role          = aws_iam_role.lambda_exec_role.arn
  environment {
  }
  tags = {
    Name        = "Data Process Lambda"
    Environment = var.environment
  }
}
