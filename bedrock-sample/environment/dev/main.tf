module "bedrock" {
  source = "../../modules/bedrock"

  prefix             = var.prefix
  region             = var.aws_region
  model_id           = var.model_id
  environment        = var.environment
  iam_user_name      = var.iam_user_name
  enable_budget      = var.enable_budget
  monthly_budget_usd = var.monthly_budget_usd
  notification_email = var.notification_email
}
