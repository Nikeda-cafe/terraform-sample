variable "prefix" {
  description = "Resource prefix (e.g. dev-, prod-)"
  type        = string
  default     = "dev-"
}

variable "region" {
  description = "AWS region for Bedrock (e.g. us-east-1)"
  type        = string
  default     = "us-east-1"
}

variable "model_id" {
  description = "Allowed model pattern (restricted to Haiku models)"
  type        = string
  default     = "*anthropic.claude*haiku*"
}

variable "environment" {
  description = "Deployment environment (e.g. dev, prod)"
  type        = string
  default     = "dev"
}

variable "iam_user_name" {
  description = "Name of the dedicated IAM user for Claude Code"
  type        = string
  default     = "claude-code-bedrock-user"
}

variable "enable_budget" {
  description = "Whether to create an AWS Budgets cost alert"
  type        = bool
  default     = true
}

variable "monthly_budget_usd" {
  description = "Monthly overall budget limit in USD for cost alert (Account-wide)"
  type        = number
  default     = 20
}

variable "notification_email" {
  description = "Notification email address for AWS Budgets alert (Optional)"
  type        = string
  default     = ""
}
