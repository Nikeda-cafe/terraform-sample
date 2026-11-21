output "iam_user_name" {
  description = "IAM user name for Claude Code"
  value       = module.bedrock.iam_user_name
}

output "access_key_id" {
  description = "AWS Access Key ID for Claude Code"
  value       = module.bedrock.access_key_id
}

output "secret_access_key" {
  description = "AWS Secret Access Key for Claude Code (sensitive)"
  value       = module.bedrock.secret_access_key
  sensitive   = true
}

output "claude_code_setup_instructions" {
  description = "Instructions and shell exports to configure Claude Code for Bedrock (Haiku only, Latest: Haiku 4.5)"
  value       = <<-EOT
    ================================================================================
    Claude Code (Amazon Bedrock - Claude Haiku専用) セットアップ手順
    ================================================================================

    1. AWS CLI プロファイルの設定:
       aws configure --profile claude-bedrock
       - AWS Access Key ID: (terraform output -raw access_key_id の値)
       - AWS Secret Access Key: (terraform output -raw secret_access_key の値)
       - Default region name: us-east-1
       - Default output format: json

    2. シェル環境変数のエクスポート (最新: Haiku 5.5):
       export AWS_PROFILE=claude-bedrock
       export CLAUDE_CODE_USE_BEDROCK=1
       export AWS_REGION=us-east-1
       export ANTHROPIC_MODEL='us.anthropic.claude-haiku-5-5'
       export ANTHROPIC_DEFAULT_HAIKU_MODEL='us.anthropic.claude-haiku-5-5'

    3. Claude Code の実行確認:
       claude -p "Hello from Bedrock! Which model are you?"

    ================================================================================
  EOT
}
