# Ansible ハンズオン用 Terraform

このディレクトリには、Ansibleハンズオン用のEC2インスタンスを構築するためのTerraform設定が含まれています。

## リソース構成

### EC2インスタンス（3台）
- **ansible-master**: Ansibleコントロール・ノード（Ansibleをインストール）
- **ansible-dev1**: マネージドノード1
- **ansible-dev2**: マネージドノード2

すべてのインスタンスは以下の特性を持ちます：
- インスタンスタイプ: t2.micro（最小スペック）
- 用途: ハンズオン・学習用
- アクセス方法: AWS Systems Manager Session Manager（AWS CLIまたはマネジメントコンソールから接続）
- 配置先: VPC内のパブリックサブネット（インターネットゲートウェイへのルートが必要）
- パブリックIPを割り当てますが、セキュリティグループでインターネットからのインバウンド通信は許可しません

## セットアップ

### 前提条件

- Terraform >= 1.0
- AWS CLI設定済み
- 適切なIAM権限（EC2、IAM、Systems Manager関連）

### 変数の設定

`environment/dev/terraform.tfvars`ファイルを作成し、以下の変数を設定してください：

```hcl
aws_region = "ap-northeast-1"
environment = "dev"
vpc_id      = "vpc-xxxxxxxx"      # デプロイ対象のVPC ID
```

VPC内で `Name` タグが `udemy-aws-container-subnet-public` で始まるサブネットを自動選択します。そのサブネットにインターネットゲートウェイへのルートがあることを確認してください。

### デプロイ

```bash
cd environment/dev

# Terraform初期化
terraform init

# 計画確認
terraform plan

# 適用
terraform apply
```

## 使用方法

### Session Managerでのアクセス

```bash
# AWS CLI経由でアクセス
aws ssm start-session --target <instance-id> --region ap-northeast-1
```

### マネジメントコンソールでのアクセス

1. AWS マネジメントコンソール → EC2
2. インスタンスを選択
3. 接続 → Session Manager → 接続

### インスタンス間のSSH接続

Terraformで共通のSSH鍵ペアを生成し、作成した3台すべてに公開鍵を配布します。適用後、masterサーバーのホームディレクトリに秘密鍵を保存します。

```bash
cd ansible/environment/dev
terraform output -raw ansible_private_key > ~/.ssh/ansible.pem
chmod 600 ~/.ssh/ansible.pem
```

`terraform apply` の完了後、`ansible_instances` 出力の各インスタンスの `private_ip` をインベントリに設定して接続します。

```ini
[dev]
ansible-dev1 ansible_host=<dev1のプライベートIP>
ansible-dev2 ansible_host=<dev2のプライベートIP>
```

```bash
ansible dev -i ~/inventory.txt \
  -m ping \
  --private-key ~/.ssh/ansible.pem \
  -u ec2-user
```

## 破棄

リソースを削除する場合：

```bash
cd environment/dev
terraform destroy
```

## モジュール構造

```
ansible/
├── modules/
│   ├── iam/              # IAMロールとインスタンスプロフィール
│   ├── security_group/   # セキュリティグループ
│   └── ec2_instance/     # EC2インスタンス定義
├── environment/
│   └── dev/              # 開発環境設定
└── README.md
```

## 注意事項

- このセットアップはハンズオン・学習目的です
- 本番環境での使用は推奨されません
- 適切なセキュリティグループルールを設定してください
