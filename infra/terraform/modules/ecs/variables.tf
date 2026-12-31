variable "project_settings" {
  description = "The Project setting for the url-shortner"

  type = object({
    aws_region                 = string
    github_org                 = string
    project_name               = string
    github_repo                = string
    environment                = string
    github_repository_id       = string
    github_repository_owner_id = string
  })
}

variable "cluster_settings" {
  description = "Settings for the ECS cluster"

  type = object({
    name = string
  })
}

variable "execution_roles" {
  description = "Execution role inputs keyed by service name."
  type = map(object({
    ecr_repository_arn = string
    log_group_arn      = string
    secret_arn         = list(string)
    secrets_kms_arn    = string
  }))
}

variable "task_roles" {
  description = "Task roles keyed by service name."
  type = map(object({
    sqs_actions   = list(string)
    sqs_queue_arn = string
    kms_actions   = list(string)
    sqs_kms_arn   = string
  }))
}

variable "task_definitions" {
  description = "Task definition settings keyed by service name."
  type = map(object({
    cpu                      = string
    memory                   = string
    network_mode             = string
    requires_compatibilities = list(string)
    container_port           = optional(number)
    image_repository_url     = string
    image_tag                = string
    log_group_name           = string
    environment_variables    = map(string)
    secrets                  = map(string)
  }))
}

variable "load_balanced_services" {
  description = "Load balanced service settings keyed by service name."
  type = map(object({
    # alarm_names = list(string)
    desired_count                     = number
    health_check_grace_period_seconds = number
    launch_type                       = string
    availability_zone_rebalancing     = string

    deployment_controller = object({
      type = string
    })

    deployment_configuration = object({
      strategy             = string
      bake_time_in_minutes = number
      linear_configuration = object({
        step_percent              = number
        step_bake_time_in_minutes = number
      })
    })

    load_balancer = object({
      target_group_arn = string
      container_name   = string
      container_port   = number
      advanced_configuration = object({
        alternate_target_group_arn = string
        production_listener_rule   = string
        test_listener_rule         = string
      })
    })

    network_configuration = object({
      private_subnets    = list(string)
      security_group_ids = list(string)
      assign_public_ip   = bool
    })
  }))
}



variable "ecs_worker_service" {
  description = "Configuration for the ECS worker service"
  type = object({
    desired_count                      = number
    launch_type                        = string
    deployment_minimum_healthy_percent = number
    deployment_maximum_percent         = number
    deployment_circuit_breaker = object({
      enable   = bool
      rollback = bool
    })
    network_configuration = object({
      private_subnets    = list(string)
      security_group_ids = list(string)
    })
  })
}
