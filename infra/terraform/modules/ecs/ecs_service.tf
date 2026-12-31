resource "aws_ecs_service" "this" {
  for_each = var.load_balanced_services

  name                              = "${var.project_settings.project_name}-${var.project_settings.environment}-${each.key}"
  cluster                           = aws_ecs_cluster.this.id
  availability_zone_rebalancing     = each.value.availability_zone_rebalancing
  desired_count                     = each.value.desired_count
  launch_type                       = each.value.launch_type
  health_check_grace_period_seconds = each.value.health_check_grace_period_seconds
  task_definition                   = aws_ecs_task_definition.this[each.key].arn


  deployment_controller {
    type = each.value.deployment_controller.type
  }

  deployment_configuration {
    strategy             = each.value.deployment_configuration.strategy
    bake_time_in_minutes = each.value.deployment_configuration.bake_time_in_minutes

    linear_configuration {
      step_percent              = each.value.deployment_configuration.linear_configuration.step_percent
      step_bake_time_in_minutes = each.value.deployment_configuration.linear_configuration.step_bake_time_in_minutes
    }
  }

  # alarms {
  #   alarm_names = each.value.alarm_names
  #   enable      = true
  #   rollback    = true
  # }

  network_configuration {
    subnets          = each.value.network_configuration.private_subnets
    security_groups  = each.value.network_configuration.security_group_ids
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = each.value.load_balancer.target_group_arn
    container_name   = each.value.load_balancer.container_name
    container_port   = each.value.load_balancer.container_port

    advanced_configuration {
      alternate_target_group_arn = each.value.load_balancer.advanced_configuration.alternate_target_group_arn
      production_listener_rule   = each.value.load_balancer.advanced_configuration.production_listener_rule
      role_arn                   = aws_iam_role.ecs_infrastructure.arn
      test_listener_rule         = each.value.load_balancer.advanced_configuration.test_listener_rule
    }
  }

  lifecycle {
    ignore_changes = [task_definition, desired_count]
  }
}


resource "aws_ecs_service" "worker" {
  name            = "${var.project_settings.project_name}-${var.project_settings.environment}-worker"
  cluster         = aws_ecs_cluster.this.id
  desired_count   = var.ecs_worker_service.desired_count
  launch_type     = var.ecs_worker_service.launch_type
  task_definition = aws_ecs_task_definition.this["worker"].arn

  deployment_minimum_healthy_percent = var.ecs_worker_service.deployment_minimum_healthy_percent
  deployment_maximum_percent         = var.ecs_worker_service.deployment_maximum_percent

  deployment_circuit_breaker {
    enable   = var.ecs_worker_service.deployment_circuit_breaker.enable
    rollback = var.ecs_worker_service.deployment_circuit_breaker.rollback
  }

  network_configuration {
    subnets          = var.ecs_worker_service.network_configuration.private_subnets
    security_groups  = var.ecs_worker_service.network_configuration.security_group_ids
    assign_public_ip = false
  }

  lifecycle {
    ignore_changes = [task_definition, desired_count]
  }
}
