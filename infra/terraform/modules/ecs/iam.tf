resource "aws_iam_role" "ecs_infrastructure" {
  name               = "${var.project_settings.project_name}-${var.project_settings.environment}-ecs-infrastructure"
  assume_role_policy = data.aws_iam_policy_document.ecs_infrastructure_assume_role.json
}

resource "aws_iam_role_policy_attachment" "ecs_infrastructure_attach" {
  role       = aws_iam_role.ecs_infrastructure.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonECSInfrastructureRolePolicyForLoadBalancers"
}


resource "aws_iam_role" "ecs_execution" {
  for_each = var.execution_roles

  name               = "${var.project_settings.project_name}-${var.project_settings.environment}-${each.key}"
  assume_role_policy = data.aws_iam_policy_document.ecs_task_assume.json
}

resource "aws_iam_role_policy" "ecs_execution" {
  for_each = var.execution_roles

  role   = aws_iam_role.ecs_execution[each.key].id
  policy = data.aws_iam_policy_document.execution[each.key].json
}


resource "aws_iam_role" "ecs_task" {
  for_each = var.task_roles

  name               = "${var.project_settings.project_name}-${var.project_settings.environment}-${each.key}-task"
  assume_role_policy = data.aws_iam_policy_document.ecs_task_assume.json
}

resource "aws_iam_role_policy" "ecs_task" {
  for_each = var.task_roles

  role   = aws_iam_role.ecs_task[each.key].id
  policy = data.aws_iam_policy_document.ecs_task[each.key].json
}
