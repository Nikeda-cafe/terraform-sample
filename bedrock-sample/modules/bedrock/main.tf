terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0.0"
    }
  }
}

# ---------------------------------------------------------------------------------------------------------------------
# IAM User & Access Key for Claude Code
# ---------------------------------------------------------------------------------------------------------------------
resource "aws_iam_user" "claude_code" {
  name = "${var.prefix}${var.iam_user_name}"
  tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
    Purpose     = "Claude Code CLI on Bedrock"
  }
}

resource "aws_iam_access_key" "claude_code" {
  user = aws_iam_user.claude_code.name
}

# ---------------------------------------------------------------------------------------------------------------------
# IAM Policy: Strictly restricted to Bedrock and Claude Haiku models only
# ---------------------------------------------------------------------------------------------------------------------
data "aws_iam_policy_document" "claude_bedrock_policy" {
  # 1. Allow invocation ONLY for Claude Haiku models (Foundation models & Inference profiles)
  statement {
    sid    = "AllowClaudeHaikuInvocationOnly"
    effect = "Allow"
    actions = [
      "bedrock:InvokeModel",
      "bedrock:InvokeModelWithResponseStream",
      "bedrock:CountTokens"
    ]
    resources = [
      "arn:aws:bedrock:*::foundation-model/anthropic.claude*haiku*",
      "arn:aws:bedrock:*:*:inference-profile/*anthropic.claude*haiku*",
      "arn:aws:bedrock:*:*:application-inference-profile/*"
    ]
  }

  # 2. Allow discovering Inference Profiles matching Claude Haiku
  statement {
    sid    = "AllowClaudeHaikuInferenceProfileDiscovery"
    effect = "Allow"
    actions = [
      "bedrock:GetInferenceProfile",
      "bedrock:ListInferenceProfiles"
    ]
    resources = [
      "arn:aws:bedrock:*:*:inference-profile/*anthropic.claude*haiku*",
      "arn:aws:bedrock:*:*:application-inference-profile/*"
    ]
  }

  # 3. Allow Marketplace subscription check strictly via Bedrock
  statement {
    sid    = "AllowMarketplaceViaBedrockOnly"
    effect = "Allow"
    actions = [
      "aws-marketplace:ViewSubscriptions",
      "aws-marketplace:Subscribe"
    ]
    resources = ["*"]
    condition {
      test     = "StringEquals"
      variable = "aws:CalledViaLast"
      values   = ["bedrock.amazonaws.com"]
    }
  }
}

resource "aws_iam_policy" "claude_code" {
  name        = "${var.prefix}claude-code-bedrock-haiku-policy"
  description = "Strict least-privilege policy allowing Claude Code to access only Bedrock Claude Haiku models"
  policy      = data.aws_iam_policy_document.claude_bedrock_policy.json
}

resource "aws_iam_user_policy_attachment" "claude_code" {
  user       = aws_iam_user.claude_code.name
  policy_arn = aws_iam_policy.claude_code.arn
}

# ---------------------------------------------------------------------------------------------------------------------
# Cost Guard: AWS Budgets Monthly Overall Alert (Account-wide, Optional)
# ---------------------------------------------------------------------------------------------------------------------
resource "aws_budgets_budget" "overall_monthly" {
  count        = var.enable_budget ? 1 : 0
  name         = "${var.prefix}overall-monthly-budget"
  budget_type  = "COST"
  limit_amount = tostring(var.monthly_budget_usd)
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  dynamic "notification" {
    for_each = var.notification_email != "" ? [80, 100] : []
    content {
      comparison_operator        = "GREATER_THAN"
      threshold                  = notification.value
      threshold_type             = "PERCENTAGE"
      notification_type          = "ACTUAL"
      subscriber_email_addresses = [var.notification_email]
    }
  }
}
