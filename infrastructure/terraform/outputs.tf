output "monitoring_system_lambda_arn" {
  description = "O ARN da função Lambda de ingestão de dados"
  value       = aws_lambda_function.data_ingest.arn
}

output "monitoring_system_bucket_name" {
  description = "O nome do bucket S3 do sistema de monitoramento"
  value       = aws_s3_bucket.monitoring_bucket.bucket
}

output "billing_alert_topic_arn" {
  description = "O ARN do tópico SNS para o alarme de faturamento."
  value       = aws_sns_topic.billing_alert_topic.arn
}

output "ec2_cpu_alarm_arn" {
  description = "O ARN do alarme do CloudWatch para alta utilização de CPU do EC2."
  value       = aws_cloudwatch_metric_alarm.ec2_cpu_alarm.arn
}
