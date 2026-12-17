# Terraform プロジェクト向け Copilot 指示

## プロジェクト概要

AWS インフラをサービス指向で管理する **Terraform モノレポ**です。複数のアプリケーション（Next.js、Express、Laravel）と、共有インフラ（RDS、踏み台、VPC エンドポイント）を扱います。各サービスと共有インフラは、環境（dev / prod）ごとに分けた独自のルートモジュールを持ちます。

**主要なパス:**
- `/shared/` - 共有インフラ（RDS MySQL、EC2 踏み台、VPC エンドポイント）
- `/nextjs-app/` - Next.js アプリケーションの ECS インフラ
- `/express-app/` - Express アプリケーションの ECS インフラ
- `/laravel-app/` - Laravel アプリケーションの ECS インフラ（設定あり）
- `/docs/` - アーキテクチャと設計のドキュメント

## プロジェクト構成

```
terraform/
├── shared/
│   ├── modules/
│   │   ├── rds/             # MySQL RDS インスタンスモジュール
│   │   ├── bastion/         # EC2 踏み台ホストモジュール
│   │   └── vpc-endpoints/   # ECR / CloudWatch 用 VPC エンドポイント
│   └── environment/
│       ├── dev/             # 開発環境のデプロイ
│       └── prod/            # 本番環境のデプロイ
├── {nextjs|express|laravel}-app/
│   ├── modules/
│   │   └── ecs/             # ECS クラスター、サービス、ALB
│   └── environment/
│       ├── dev/
│       └── prod/
└── docs/
    ├── overview.md          # アーキテクチャ概要
    └── /shared/modules/
        ├── DESIGN.md        # アーキテクチャとネットワーク設計
        └── SPECIFICATION.md # 実装仕様
```

## デプロイ順序（重要）

ECS サービスが ECR からイメージを取得できるようにするには、先に VPC エンドポイントをデプロイする必要があります。

1. **shared**（VPC エンドポイント、RDS、踏み台）
2. **nextjs-app**
3. **express-app**
4. **laravel-app**（必要な場合）

## Terraform の作業手順

### 基本コマンド

Terraform コマンドは、すべて環境ごとのディレクトリ（`{service}/environment/{dev|prod}/`）で実行します。

```bash
# service/environment/dev ディレクトリから実行:
terraform init          # ワークスペースの初期化（クローン後に必須）
terraform plan          # 変更のプレビュー
terraform apply         # 変更の適用
terraform destroy       # インフラの削除（慎重に使う）
```

### 例: 共有インフラを dev にデプロイする

```bash
cd shared/environment/dev
terraform init
terraform plan
terraform apply
```

### 適用せずに変更を確認する

```bash
cd {service}/environment/{dev|prod}
terraform plan -out=tfplan
# プランファイルを確認する
terraform apply tfplan
```

## バックエンド設定

- **種類:** S3 リモートバックエンド
- **バケット:** `sample-terraform-state-bucket-na`
- **state キー:** `{service}/{environment}/terraform.tfstate`
  - 例: `shared/dev/terraform.tfstate`、`nextjs-app/prod/terraform.tfstate`
- **リージョン:** ap-northeast-1（東京）

state ファイルは **サービスと環境ごとに分離** されており、独立してデプロイできます。

## 設定管理

### Terraform 変数

各環境は `terraform.tfvars` で設定します。

```bash
shared/environment/dev/terraform.tfvars
```

**共通変数:**
- `environment` - `"dev"` または `"prod"`
- `prefix` - リソース名のプレフィックス（例: `"dev-"`、`"prod-"`）
- `region` - AWS リージョン（ap-northeast-1）
- `tags` - 全リソースに付与する共通タグ

**サービス固有の変数:**
- **shared:** `db_name`、`db_master_username`、`db_master_password`、`allocated_storage`、`bastion_instance_type`
- **ECS アプリ:** インスタンスタイプ、希望タスク数、コンテナイメージ URI、ポートマッピング

パスワードやシークレットなどの機密値は、`.gitignore`（`*.tfvars`）により git から除外します。

### モジュールの使い方

モジュールは `modules/` 配下に置き、ルートモジュールの `main.tf` から参照します。

```hcl
module "rds" {
  source = "../../modules/rds"
  environment = var.environment
  # ... モジュールへ変数を渡す
}
```

**主なモジュール:**
- `rds` - セキュリティグループとサブネットグループを含む MySQL データベースインスタンス
- `bastion` - Session Manager 経由で DB に安全にアクセスするための EC2 インスタンス
- `vpc-endpoints` - ECR と CloudWatch Logs 用の VPC エンドポイント
- `ecs` - ECS クラスター、サービス、ALB（アプリモジュール間で共通）

## AWS リソースとネットワーク

### 既存の AWS インフラ

Terraform コードは、タグや名前のフィルタで既存リソースを参照します。

- **VPC:** `udemy-aws-container-vpc`（CIDR: 10.0.0.0/16）
- **パブリックサブネット:** `udemy-aws-container-subnet-public*` のタグ
- **プライベートサブネット:** `udemy-aws-container-subnet-private*` のタグ
- **ECR リポジトリ:** ECS タスク定義から名前で参照

リソースは ID をハードコードせず、`data` ソース（例: `data.aws_vpc`、`data.aws_subnets`）で検索します。

### ネットワークセキュリティ

- **RDS:** 踏み台のセキュリティグループからのみアクセス可能（ポート 3306）
- **踏み台:** AWS Session Manager 経由でアクセス（IAM。SSH 鍵は不要）
- **ECS:** 受信トラフィックは ALB が処理し、タスクは踏み台経由で RDS と通信する
- **VPC エンドポイント:** インターネットゲートウェイを使わず、ECR と CloudWatch へプライベートに通信できる

## 開発上の慣例

### プルリクエストのレビュー

- **言語:** プルリクエストのレビュー、レビューコメント、レビュー概要はすべて日本語で書く。

### インフラを変更する前に

1. 関連ドキュメントを読む:
   - `docs/overview.md` - 全体のアーキテクチャ
   - `shared/modules/DESIGN.md` - ネットワークとセキュリティの設計
   - `shared/modules/SPECIFICATION.md` - モジュールの実装詳細

2. `terraform plan` を実行し、変更を慎重に確認する:
   ```bash
   cd {service}/environment/{env}
   terraform plan
   ```

3. 適用前にリソースの依存関係を把握する:
   - `shared` を先にデプロイする
   - アプリモジュールは共有インフラに依存する

### コード構成の規約

- **ファイル構成:** 各モジュールは関連リソースごとにファイルを分ける（`security_group.tf`、`db_instance.tf` など）
- **変数名:** `snake_case` を使う。機密の変数には `sensitive = true` を付ける
- **リソース名:** 環境を区別するため `var.prefix` を付ける（例: `"${var.prefix}rds-sg"`）
- **データソース:** リソース ID のハードコードではなく、タグによる検索を使う
- **出力:** 各モジュールは、他モジュールが必要とする主要なリソース ID / ARN を出力する

### リソースの同期

`ecs` モジュールは `nextjs-app` と `express-app` の **両方に複製** されています。片方を変更したら、もう片方へも手動で反映してください。

## Checkov によるセキュリティスキャン（任意）

AWS Documentation と Terraform の MCP サーバーが設定されています（`.cursor/mcp.json` を参照）。セキュリティ上の問題は、Checkov を手動で実行して確認できます。

```bash
checkov --framework terraform --directory ./
```

## state 移行時の注意

旧来の `environment/{dev|prod}` 構成から、サービス分割後の構成へ移行する場合:

1. `terraform state mv`、または `terraform state pull` / `push` でリソースを移す
2. `vpc_endpoints` のリソースは `shared` へ移す
3. `ecs` のリソースは対応するアプリモジュールへ移す
4. 移行後、古い `.terraform/` ディレクトリは削除する（`init` で再生成される）

## 便利なヒント

- **構文チェック**（AWS 認証情報なし）: `terraform validate`
- **コード整形:** `terraform fmt -recursive`（リポジトリルートから）
- **現在の state を確認:** `terraform state list` と `terraform state show <resource>`
- **デバッグ出力:** コマンド実行前に環境変数 `TF_LOG=DEBUG` を設定する
- **内容を固定したドライラン:** `terraform plan -out=tfplan` でプランを保存し、`terraform apply tfplan` でその内容だけを適用する

## トラブルシューティング

### バックエンドのロック

ロックファイルで Terraform が止まっている場合:

```bash
terraform force-unlock <LOCK_ID>
```

### ドリフトの検出

実際の AWS リソースが state とずれていないか確認するには:

```bash
terraform plan
```

大きなドリフトがある場合は、適用前に変更内容を慎重に確認してください。

### state ファイルが見つからない

S3 バックエンドのバケットが存在し、AWS 認証情報が設定されていることを確認してください。


```bash
aws s3 ls s3://sample-terraform-state-bucket-na/
```

## MCP サーバー

`.cursor/mcp.json` には次の MCP サーバーが設定されています。

- **awslabs.aws-documentation-mcp-server** - AWS ドキュメントの検索
- **awslabs.terraform-mcp-server** - Terraform プロバイダーのドキュメントと検証

