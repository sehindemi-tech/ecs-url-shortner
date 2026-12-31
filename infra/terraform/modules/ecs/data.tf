data "aws_caller_identity" "current" {}

data "aws_iam_policy_document" "ecs_infrastructure_assume_role" {
  statement {
    sid    = "AllowAccessToECSForInfrastructureManagement"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["ecs.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

#### Task roles
data "aws_iam_policy_document" "ecs_task_assume" {
  statement {
    sid    = "AllowAccessToECSForTask"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }

    condition {
      test     = "ArnLike"
      variable = "aws:SourceArn"
      values   = ["arn:aws:ecs:${var.project_settings.aws_region}:${data.aws_caller_identity.current.account_id}:*"]
    }
  }
}

data "aws_iam_policy_document" "execution" {
  for_each = var.execution_roles

  statement {
    sid = "EcrAuthorization"
    actions = [
      "ecr:GetAuthorizationToken"
    ]
    resources = ["*"]
  }

  statement {
    sid = "EcrPull"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:GetDownloadUrlForLayer",
      "ecr:BatchGetImage",
    ]
    resources = [each.value.ecr_repository_arn]
  }

  statement {
    sid = "LogsWrite"
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]
    resources = ["${each.value.log_group_arn}:*"]
  }

  statement {
    sid = "SecretsRead"
    actions = [
      "secretsmanager:GetSecretValue"
    ]
    resources = each.value.secret_arn
  }

  statement {
    sid = "SecretsKeyDecrypt"
    actions = [
      "kms:Decrypt"
    ]
    resources = [each.value.secrets_kms_arn]
  }
}


data "aws_iam_policy_document" "ecs_task" {
  for_each = var.task_roles

  statement {
    sid       = "SqsQueue"
    actions   = each.value.sqs_actions
    resources = [each.value.sqs_queue_arn]
  }

  statement {
    sid       = "SqsKey"
    actions   = each.value.kms_actions
    resources = [each.value.sqs_kms_arn]
  }
}
