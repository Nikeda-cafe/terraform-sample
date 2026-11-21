# Claude Code向け Amazon Bedrock (Claude Haiku専用) 環境

このTerraform構成は、**Claude Code CLI を Amazon Bedrock 経由で安全・安価に利用するための専用インフラ**を構築します。

---

## 🔒 セキュリティと制限仕様

- **モデル制限**: **Claude Haiku 系モデル（最新の Haiku 4.5 および将来の 5 系）のみ**にアクセスを厳格に制限。
  - Sonnet, Opus や他社モデル（Amazon Titan, Meta Llama等）へのアクセスは**すべて拒否 (403 Access Denied)** されます。
- **サービス制限**: S3, EC2, Lambda, RDS, IAM 等の他AWSサービスへのアクセスは**一切不可**。
- **コスト保護**: アカウント全体を対象とした月額上限予算（デフォルト $20/月）の AWS Budgets アラートを設定可能。

---

## 📋 事前準備: AWSコンソールでの Model Access 申請（初回のみ）

AnthropicのClaudeモデルをBedrockで利用するには、AWS側の規約によりマネジメントコンソールから利用申請が必要です。

1. [AWS マネジメントコンソール](https://console.aws.amazon.com/) にログインし、リージョンを **バージニア北部 (`us-east-1`)** に切り替えます。
2. 検索バーから **Amazon Bedrock** を開き、左メニューの **Model access** を選択します。
3. **Enable specific models**（または Manage model access）をクリックします。
4. **Anthropic** セクションの **Claude 3.5 Haiku** または **Claude Haiku 4.5** にチェックを入れます。
   - ※ 初回の場合は「Submit use case details」（簡単な利用目的の入力）が求められますので、個人開発用途等を入力して送信します。
5. 数分〜即座にステータスが **Access granted (利用可能)** になります。

---

## 🚀 デプロイ手順

### 1. ディレクトリ移動
```bash
cd bedrock-sample/environment/dev
```

### 2. 設定確認
`terraform.tfvars` を開き、必要に応じて設定を調整します。
```hcl
aws_region            = "us-east-1"
environment           = "dev"
iam_user_name         = "claude-code-bedrock-user"
allowed_model_pattern = "*anthropic.claude*haiku*"
enable_budget         = true
monthly_budget_usd    = 20
notification_email    = "" # メール通知が必要な場合は指定
```

### 3. 初期化と実行計画
```bash
terraform init
terraform plan
```

### 4. リソース作成
```bash
terraform apply
```

---

## 💻 デプロイ後のローカル環境セットアップ

### 1. AWS CLI プロファイルの設定
Terraformの output からアクセスキーを取得し、プロファイルを設定します。

```bash
# Access Key ID と Secret Access Key を取得
ACCESS_KEY_ID=$(terraform output -raw access_key_id)
SECRET_ACCESS_KEY=$(terraform output -raw secret_access_key)

# AWS CLI プロファイル 'claude-bedrock' に登録
aws configure set aws_access_key_id "$ACCESS_KEY_ID" --profile claude-bedrock
aws configure set aws_secret_access_key "$SECRET_ACCESS_KEY" --profile claude-bedrock
aws configure set region us-east-1 --profile claude-bedrock
```

### 2. Claude Code 向け環境変数の設定
Claude Code を Bedrock の最新 Haiku（**Claude Haiku 5.5**: `anthropic.claude-haiku-5-5`）で動かすため、以下の環境変数を設定します：

```bash
export AWS_PROFILE=claude-bedrock
export CLAUDE_CODE_USE_BEDROCK=1
export AWS_REGION=us-east-1
export ANTHROPIC_MODEL='us.anthropic.claude-haiku-5-5'
export ANTHROPIC_DEFAULT_HAIKU_MODEL='us.anthropic.claude-haiku-5-5'
```

※ もしクロスリージョン推論プレフィックス（`us.`）なしの直接指定で動作させる場合は、以下のように指定します：
```bash
export ANTHROPIC_MODEL='anthropic.claude-haiku-5-5'
export ANTHROPIC_DEFAULT_HAIKU_MODEL='anthropic.claude-haiku-5-5'
```

### 3. 動作確認

#### ① Claude Code の起動テスト（成功することを確認）
```bash
claude -p "Hello from Bedrock! Which model are you?"
```

#### ② 権限制限テスト（他サービスが遮断されていることを確認）
```bash
# S3へのアクセスが AccessDenied (403) で拒否されること
aws s3 ls --profile claude-bedrock
```

#### ③ モデル制限テスト（他モデルが遮断されていることを確認）
```bash
# Sonnet や Titan へのアクセスが AccessDenied (403) で拒否されること
aws bedrock-runtime invoke-model \
  --model-id us.anthropic.claude-3-7-sonnet-20250219-v1:0 \
  --body '{"prompt":"test"}' \
  --profile claude-bedrock \
  --region us-east-1 /tmp/test-output.json
# => An error occurred (AccessDeniedException) when calling the InvokeModel operation
```
