resource "aws_ecs_task_definition" "this" {
  for_each = var.task_definitions

  family                   = "${var.project_settings.project_name}-${var.project_settings.environment}-${each.key}"
  cpu                      = each.value.cpu
  memory                   = each.value.memory
  network_mode             = each.value.network_mode
  requires_compatibilities = each.value.requires_compatibilities
  task_role_arn            = try(aws_iam_role.ecs_task[each.key].arn, null)
  execution_role_arn       = try(aws_iam_role.ecs_execution[each.key].arn, null)

  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "X86_64"
  }

  container_definitions = jsonencode([
    {
      name      = each.key
      image     = "${each.value.image_repository_url}:${each.value.image_tag}"
      essential = true

      portMappings = each.value.container_port == null ? [] : [
        {
          containerPort = each.value.container_port
          protocol      = "tcp"
        }
      ]

      environment = [
        for name, value in each.value.environment_variables :
        {
          name  = name
          value = value
        }
      ]

      secrets = [
        for name, value in each.value.secrets :
        {
          name      = name
          valueFrom = value
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = each.value.log_group_name
          "awslogs-region"        = var.project_settings.aws_region
          "awslogs-stream-prefix" = each.key
        }
      }
    }
  ])
}
