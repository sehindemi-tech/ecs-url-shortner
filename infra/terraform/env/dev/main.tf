module "networking" {
  source                         = "../../modules/networking"
  vpc_settings                   = var.vpc_settings
  subnet_settings                = var.subnet_settings
  project_settings               = var.project_settings
  interface_endpoints            = var.interface_endpoints
  vpc_endpoint_security_group_id = module.security.vpc_endpoint_security_group_id
  vpc_flow_log_settings = merge(
    var.vpc_flow_log_settings,
    {
      log_destination = module.monitoring.vpc_flow_log_cloudwatch_log_group_name
    }
  )
}

module "security" {
  source            = "../../modules/security"
  vpc_id            = module.networking.vpc_id
  project_settings  = var.project_settings
  alb_ingress_rules = var.alb_ingress_rules
  security_groups   = var.security_groups
  sg_flows          = var.sg_flows
  s3_prefix_list_id = module.networking.s3_gateway_vpc_endpoint_id
  kms_keys          = var.kms_keys
  key_role_arns     = {}
}

module "monitoring" {
  source                             = "../../modules/monitoring"
  project_settings                   = var.project_settings
  vpc_flow_logs_cloudwatch_log_group = var.vpc_flow_logs_cloudwatch_log_group
  cloudwatch_log_groups              = var.cloudwatch_log_groups
  kms_key_arn                        = module.security.keys_arns["cloudwatch_logs"]
  alert_email                        = var.alert_email
  ecs_running_task_alarms            = var.ecs_running_task_alarms
  cluster_name                       = var.cluster_name
  ecs_service_names                  = var.ecs_service_names
  dlq_alarm                          = var.dlq_alarm
  dlq_name                           = var.dlq_name
  rds_alarm                          = var.rds_alarm
  db_instance_identifier             = var.db_instance_identifier
}

module "dns" {
  source                = "../../modules/dns"
  project_settings      = var.project_settings
  dashboard_domain_name = var.dashboard_domain_name
  alb_settings = {
    dns_name = module.alb.alb_dns_name
    zone_id  = module.alb.alb_zone_id
  }
  records = var.records
}

module "rds" {
  source           = "../../modules/rds"
  project_settings = var.project_settings
  # vpc_id                    = module.networking.vpc_id
  private_subnet_ids        = module.networking.private_subnet_ids
  rds_kms_arn               = module.security.keys_arns["rds"]
  db_parameter_group_family = var.db_parameter_group_family
  db_parameters             = var.db_parameters
  db_instance               = var.db_instance
  rds_security_group_ids    = [module.security.security_group_ids["rds"]]
  secrets_manager_kms_arn   = module.security.keys_arns["secrets_manager"]

}

module "elasticache" {
  source                         = "../../modules/elasticache"
  project_settings               = var.project_settings
  private_subnet_ids             = module.networking.private_subnet_ids
  elasticache_family             = var.elasticache_family
  elasticache_parameters         = var.elasticache_parameters
  elastic_cache_kms_arn          = module.security.keys_arns["elasticache"]
  elasticache_security_group_ids = [module.security.security_group_ids["redis"]]
  secrets_manager_kms_arn        = module.security.keys_arns["secrets_manager"]
  elasticache_replication_group  = var.elasticache_replication_group
}


module "sqs" {
  source           = "../../modules/sqs"
  project_settings = var.project_settings
  dlq_settings     = var.dlq_settings
  sqs_kms_key_id   = module.security.keys_arns["sqs"]
  main_sqs_queue   = var.main_sqs_queue
}

module "alb" {
  source                   = "../../modules/alb"
  project_settings         = var.project_settings
  s3_access_logs_setting   = var.s3_access_logs_setting
  alb_settings             = var.alb_settings
  alb_security_groups      = [module.security.security_group_ids["alb"]]
  public_subnets           = module.networking.public_subnet_ids
  target_group_name_prefix = var.target_group_name_prefix
  target_groups            = var.target_groups
  health_check             = var.health_check
  vpc_id                   = module.networking.vpc_id
  http_listener            = var.http_listener
  https_listener           = var.https_listener
  acm_arn                  = module.dns.acm_arn
  listener_rules           = var.listener_rules
  test_listener            = var.test_listener
}

module "waf" {
  source              = "../../modules/waf"
  project_settings    = var.project_settings
  managed_rule_groups = var.managed_rule_groups
  alb_arn             = module.alb.alb_arn
  waf_cloudwatch_logs = {
    log_retention_days = var.waf_cloudwatch_logs.log_retention_days
    log_group_kms_arn  = module.security.keys_arns["cloudwatch_logs"]
  }
}

module "ecs" {
  source           = "../../modules/ecs"
  project_settings = var.project_settings
  cluster_settings = var.cluster_settings
  execution_roles = {
    api = {
      ecr_repository_arn = data.aws_ecr_repository.this["api"].arn
      log_group_arn      = module.monitoring.cloudwatch_log_group_arns["front_end"]
      secret_arn         = [module.rds.rds_secrets_arn, module.elasticache.redis_url_secret_arn]
      secrets_kms_arn    = module.security.keys_arns["secrets_manager"]
    }

    dashboard = {
      ecr_repository_arn = data.aws_ecr_repository.this["dashboard"].arn
      log_group_arn      = module.monitoring.cloudwatch_log_group_arns["dashboard"]
      secret_arn         = [module.rds.rds_secrets_arn]
      secrets_kms_arn    = module.security.keys_arns["secrets_manager"]
    }

    worker = {
      ecr_repository_arn = data.aws_ecr_repository.this["worker"].arn
      log_group_arn      = module.monitoring.cloudwatch_log_group_arns["worker"]
      secret_arn         = [module.rds.rds_secrets_arn]
      secrets_kms_arn    = module.security.keys_arns["secrets_manager"]
    }
  }

  task_roles = {
    api = {
      sqs_actions   = ["sqs:SendMessage"]
      sqs_queue_arn = module.sqs.sqs_queue_arn
      kms_actions   = ["kms:GenerateDataKey", "kms:Decrypt"]
      sqs_kms_arn   = module.security.keys_arns["sqs"]
    }

    worker = {
      sqs_actions   = ["sqs:ReceiveMessage", "sqs:DeleteMessage", "sqs:GetQueueAttributes"]
      sqs_queue_arn = module.sqs.sqs_queue_arn
      kms_actions   = ["kms:Decrypt"]
      sqs_kms_arn   = module.security.keys_arns["sqs"]
    }
  }

  task_definitions = {
    api = {
      cpu                      = "256"
      memory                   = "512"
      network_mode             = "awsvpc"
      requires_compatibilities = ["FARGATE"]
      container_port           = 8080
      image_repository_url     = data.aws_ecr_repository.this["api"].repository_url
      image_tag                = data.aws_ssm_parameter.this["api"].insecure_value
      log_group_name           = module.monitoring.cloudwatch_log_group_names["front_end"]
      environment_variables = {
        SQS_QUEUE_URL = module.sqs.sqs_queue_url
        BASE_URL      = "https://${var.listener_rules["api"].host}"
      }
      secrets = {
        DATABASE_URL = "${module.rds.rds_secrets_arn}:DATABASE_URL::"
        REDIS_URL    = "${module.elasticache.redis_url_secret_arn}:REDIS_URL::"
      }
    }

    worker = {
      cpu                      = "256"
      memory                   = "512"
      network_mode             = "awsvpc"
      requires_compatibilities = ["FARGATE"]
      image_repository_url     = data.aws_ecr_repository.this["worker"].repository_url
      image_tag                = data.aws_ssm_parameter.this["worker"].insecure_value
      log_group_name           = module.monitoring.cloudwatch_log_group_names["worker"]
      environment_variables = {
        SQS_QUEUE_URL = module.sqs.sqs_queue_url
      }
      secrets = {
        DATABASE_URL = "${module.rds.rds_secrets_arn}:DATABASE_URL::"
      }
    }

    dashboard = {
      cpu                      = "256"
      memory                   = "512"
      network_mode             = "awsvpc"
      requires_compatibilities = ["FARGATE"]
      container_port           = 8081
      image_repository_url     = data.aws_ecr_repository.this["dashboard"].repository_url
      image_tag                = data.aws_ssm_parameter.this["dashboard"].insecure_value
      log_group_name           = module.monitoring.cloudwatch_log_group_names["dashboard"]
      environment_variables = {
        PORT              = "8081"
        CORS_ALLOW_ORIGIN = "https://${var.listener_rules["api"].host}"
      }
      secrets = {
        DATABASE_URL = "${module.rds.rds_secrets_arn}:DATABASE_URL::"
      }
    }
  }

  load_balanced_services = {
    api = {
      desired_count                     = 2
      health_check_grace_period_seconds = 60
      launch_type                       = "FARGATE"
      availability_zone_rebalancing     = "ENABLED"

      deployment_controller = {
        type = "ECS"
      }

      deployment_configuration = {
        strategy             = "LINEAR"
        bake_time_in_minutes = 5

        linear_configuration = {
          step_percent              = 10
          step_bake_time_in_minutes = 1
        }
      }

      load_balancer = {
        target_group_arn = module.alb.alb_target_group_arns[var.listener_rules["api"].blue_target_group]
        container_name   = "api"
        container_port   = 8080
        advanced_configuration = {
          alternate_target_group_arn = module.alb.alb_target_group_arns[var.listener_rules["api"].green_target_group]
          production_listener_rule   = module.alb.prod_listener_rule_arns["api"]
          test_listener_rule         = module.alb.test_listener_rule_arns["api"]
        }
      }

      network_configuration = {
        private_subnets    = module.networking.private_subnet_ids
        security_group_ids = [module.security.security_group_ids["front_end"]]
        assign_public_ip   = false
      }
    }

    dashboard = {
      desired_count                     = 2
      health_check_grace_period_seconds = 60
      launch_type                       = "FARGATE"
      availability_zone_rebalancing     = "ENABLED"

      deployment_controller = {
        type = "ECS"
      }

      deployment_configuration = {
        strategy             = "LINEAR"
        bake_time_in_minutes = 5

        linear_configuration = {
          step_percent              = 10
          step_bake_time_in_minutes = 1
        }
      }

      load_balancer = {
        target_group_arn = module.alb.alb_target_group_arns[var.listener_rules["dashboard"].blue_target_group]
        container_name   = "dashboard"
        container_port   = 8081
        advanced_configuration = {
          alternate_target_group_arn = module.alb.alb_target_group_arns[var.listener_rules["dashboard"].green_target_group]
          production_listener_rule   = module.alb.prod_listener_rule_arns["dashboard"]
          test_listener_rule         = module.alb.test_listener_rule_arns["dashboard"]
        }
      }

      network_configuration = {
        private_subnets    = module.networking.private_subnet_ids
        security_group_ids = [module.security.security_group_ids["dashboard"]]
        assign_public_ip   = false
      }
    }
  }

  ecs_worker_service = {
    desired_count                      = var.ecs_worker_service.desired_count
    launch_type                        = var.ecs_worker_service.launch_type
    deployment_minimum_healthy_percent = var.ecs_worker_service.deployment_minimum_healthy_percent
    deployment_maximum_percent         = var.ecs_worker_service.deployment_maximum_percent
    deployment_circuit_breaker = {
      enable   = var.ecs_worker_service.deployment_circuit_breaker.enable
      rollback = var.ecs_worker_service.deployment_circuit_breaker.rollback
    }
    network_configuration = {
      private_subnets    = module.networking.private_subnet_ids
      security_group_ids = [module.security.security_group_ids["worker"]]
    }
  }
}
