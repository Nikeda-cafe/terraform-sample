variable "aws_region" {
  description = "AWS region for Terraform provider (Bedrock models are primarily available in us-east-1)"
  type        = string
  default     = "us-east-1"
}

variable "prefix" {
  description = "Resource prefix"
  type        = string
  default     = "dev-"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}

variable "iam_user_name" {
  description = "Dedicated IAM user name for Claude Code"
  type        = string
  default     = "claude-code-bedrock-user"
}

variable "model_id" {
  description = "Allowed model pattern (covers all Claude Haiku versions including 4.5 and 5.x)"
  type        = string
  default     = "*anthropic.claude*haiku*"
}

variable "enable_budget" {
  description = "Whether to enable AWS Budgets cost guard"
  type        = bool
  default     = true
}

variable "monthly_budget_usd" {
  description = "Monthly overall budget limit in USD (Account-wide)"
  type        = number
  default     = 20
}

variable "notification_email" {
  description = "Email address for AWS Budgets notification (Optional)"
  type        = string
  default     = ""
}
