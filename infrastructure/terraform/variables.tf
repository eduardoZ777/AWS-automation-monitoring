variable "aws_region" {
  description = "The AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "The environment for the deployment (dev, prod)"
  type        = string
  default     = "dev"
}

variable "billing_alert_email" {
  description = "O endereço de e-mail para receber notificações de alerta de faturamento."
  type        = string
}

variable "ec2_instance_id" {
  description = "O ID da instância EC2 a ser monitorada pelo alarme de CPU."
  type        = string
}

variable "ec2_cpu_alarm_threshold" {
  description = "A porcentagem de utilização da CPU (e.g., 70) que ativará o alarme."
  type        = number
  default     = 70
}
