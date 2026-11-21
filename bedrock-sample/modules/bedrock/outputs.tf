output "iam_user_name" {
  description = "IAM user name created for Claude Code"
  value       = aws_iam_user.claude_code.name
}

output "iam_user_arn" {
  description = "ARN of the IAM user created for Claude Code"
  value       = aws_iam_user.claude_code.arn
}

output "iam_policy_arn" {
  description = "ARN of the strict Bedrock Haiku policy"
  value       = aws_iam_policy.claude_code.arn
}

output "access_key_id" {
  description = "Access Key ID for Claude Code"
  value       = aws_iam_access_key.claude_code.id
}

output "secret_access_key" {
  description = "Secret Access Key for Claude Code"
  value       = aws_iam_access_key.claude_code.secret
  sensitive   = true
}

output "claude_code_env_setup" {
  description = "Shell export commands required for Claude Code to run strictly on Bedrock Claude Haiku (Latest: Haiku 5.5)"
  value       = <<-EOT
    export CLAUDE_CODE_USE_BEDROCK=1
    export AWS_REGION=us-east-1
    export ANTHROPIC_MODEL='us.anthropic.claude-haiku-5-5'
    export ANTHROPIC_DEFAULT_HAIKU_MODEL='us.anthropic.claude-haiku-5-5'
  EOT
}
