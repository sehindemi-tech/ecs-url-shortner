<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | 1.15.2 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | 6.62.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | 6.62.0 |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_alb"></a> [alb](#module\_alb) | ../../modules/alb | n/a |
| <a name="module_dns"></a> [dns](#module\_dns) | ../../modules/dns | n/a |
| <a name="module_ecs"></a> [ecs](#module\_ecs) | ../../modules/ecs | n/a |
| <a name="module_elasticache"></a> [elasticache](#module\_elasticache) | ../../modules/elasticache | n/a |
| <a name="module_monitoring"></a> [monitoring](#module\_monitoring) | ../../modules/monitoring | n/a |
| <a name="module_networking"></a> [networking](#module\_networking) | ../../modules/networking | n/a |
| <a name="module_rds"></a> [rds](#module\_rds) | ../../modules/rds | n/a |
| <a name="module_security"></a> [security](#module\_security) | ../../modules/security | n/a |
| <a name="module_sqs"></a> [sqs](#module\_sqs) | ../../modules/sqs | n/a |
| <a name="module_waf"></a> [waf](#module\_waf) | ../../modules/waf | n/a |

## Resources

| Name | Type |
|------|------|
| [aws_ecr_repository.this](https://registry.terraform.io/providers/hashicorp/aws/6.62.0/docs/data-sources/ecr_repository) | data source |
| [aws_ssm_parameter.this](https://registry.terraform.io/providers/hashicorp/aws/6.62.0/docs/data-sources/ssm_parameter) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_alb_ingress_rules"></a> [alb\_ingress\_rules](#input\_alb\_ingress\_rules) | The ingress rules for the ALB security group, keyed by rule name. | <pre>map(object({<br/>    cidr_ipv4   = string<br/>    description = string<br/>    from_port   = number<br/>    to_port     = number<br/>    ip_protocol = string<br/>  }))</pre> | n/a | yes |
| <a name="input_alb_settings"></a> [alb\_settings](#input\_alb\_settings) | Settings for the ALB | <pre>object({<br/>    internal                         = bool<br/>    ip_address_type                  = string<br/>    load_balancer_type               = string<br/>    drop_invalid_header_fields       = bool<br/>    enable_cross_zone_load_balancing = bool<br/>    enable_deletion_protection       = bool<br/>    enable_http2                     = bool<br/>    enable_zonal_shift               = bool<br/>    idle_timeout_seconds             = number<br/>    health_check_log_enabled         = bool<br/>    access_logs_enabled              = bool<br/>    connection_logs_enabled          = bool<br/>  })</pre> | n/a | yes |
| <a name="input_alert_email"></a> [alert\_email](#input\_alert\_email) | Email address to receive CloudWatch alarm notifications | `string` | n/a | yes |
| <a name="input_cloudwatch_log_groups"></a> [cloudwatch\_log\_groups](#input\_cloudwatch\_log\_groups) | The cloudwatch log groups | <pre>map(object({<br/>    name                        = string<br/>    retention_in_days           = number<br/>    deletion_protection_enabled = bool<br/>    log_group_class             = string<br/>  }))</pre> | n/a | yes |
| <a name="input_cluster_name"></a> [cluster\_name](#input\_cluster\_name) | ECS cluster name, as used in the ClusterName metric dimension. | `string` | n/a | yes |
| <a name="input_cluster_settings"></a> [cluster\_settings](#input\_cluster\_settings) | Settings for the ECS cluster | <pre>object({<br/>    name = string<br/>  })</pre> | n/a | yes |
| <a name="input_dashboard_domain_name"></a> [dashboard\_domain\_name](#input\_dashboard\_domain\_name) | The domain name for the dashboard to be included as a subject alternative name in the ACM certificate. | `string` | n/a | yes |
| <a name="input_db_instance"></a> [db\_instance](#input\_db\_instance) | The configuration for the RDS DB instance | <pre>object({<br/>    skip_final_snapshot             = bool<br/>    allocated_storage               = number<br/>    allow_major_version_upgrade     = bool<br/>    apply_immediately               = bool<br/>    auto_minor_version_upgrade      = bool<br/>    backup_retention_period         = number<br/>    database_insights_mode          = string<br/>    db_name                         = string<br/>    deletion_protection             = bool<br/>    enabled_cloudwatch_logs_exports = list(string)<br/>    engine                          = string<br/>    engine_version                  = string<br/>    identifier                      = string<br/>    instance_class                  = string<br/>    maintenance_window              = string<br/>    max_allocated_storage           = number<br/>    # multi_az = bool<br/>    network_type        = string<br/>    port                = number<br/>    publicly_accessible = bool<br/>    storage_encrypted   = bool<br/>    storage_type        = string<br/>    username            = string<br/>  })</pre> | n/a | yes |
| <a name="input_db_instance_identifier"></a> [db\_instance\_identifier](#input\_db\_instance\_identifier) | The identifier of the RDS DB instance | `string` | n/a | yes |
| <a name="input_db_parameter_group_family"></a> [db\_parameter\_group\_family](#input\_db\_parameter\_group\_family) | The RDS DB parameter group family | `string` | n/a | yes |
| <a name="input_db_parameters"></a> [db\_parameters](#input\_db\_parameters) | PostgreSQL parameters  for the RDS DB parameter group | <pre>map(object({<br/>    value        = string<br/>    apply_method = string<br/>  }))</pre> | n/a | yes |
| <a name="input_dlq_alarm"></a> [dlq\_alarm](#input\_dlq\_alarm) | Configuration for the DLQ CloudWatch alarm | <pre>object({<br/>    comparison_operator = string<br/>    evaluation_periods  = number<br/>    metric_name         = string<br/>    namespace           = string<br/>    period              = number<br/>    statistic           = string<br/>    threshold           = number<br/>    actions_enabled     = bool<br/>    datapoints_to_alarm = number<br/>    treat_missing_data  = string<br/>  })</pre> | n/a | yes |
| <a name="input_dlq_name"></a> [dlq\_name](#input\_dlq\_name) | The name of the Dlq | `string` | n/a | yes |
| <a name="input_dlq_settings"></a> [dlq\_settings](#input\_dlq\_settings) | The Dead Letter Queue settings for the SQS | <pre>object({<br/>    fifo_queue                = bool<br/>    message_retention_seconds = number<br/>  })</pre> | n/a | yes |
| <a name="input_ecr_repositories"></a> [ecr\_repositories](#input\_ecr\_repositories) | ECR repositories keyed by service name. | <pre>map(object({<br/>    name = string<br/>  }))</pre> | n/a | yes |
| <a name="input_ecs_running_task_alarms"></a> [ecs\_running\_task\_alarms](#input\_ecs\_running\_task\_alarms) | Configuration for ECS running task CloudWatch alarms | <pre>map(object({<br/>    comparison_operator = string<br/>    evaluation_periods  = number<br/>    metric_name         = string<br/>    namespace           = string<br/>    period              = number<br/>    statistic           = string<br/>    threshold           = number<br/>    actions_enabled     = bool<br/>    datapoints_to_alarm = number<br/>    treat_missing_data  = string<br/>  }))</pre> | n/a | yes |
| <a name="input_ecs_service_names"></a> [ecs\_service\_names](#input\_ecs\_service\_names) | ECS service names keyed like ecs\_running\_task\_alarms. | `string` | n/a | yes |
| <a name="input_ecs_worker_service"></a> [ecs\_worker\_service](#input\_ecs\_worker\_service) | Configuration for the ECS worker service | <pre>object({<br/>    desired_count                      = number<br/>    launch_type                        = string<br/>    deployment_minimum_healthy_percent = number<br/>    deployment_maximum_percent         = number<br/>    deployment_circuit_breaker = object({<br/>      enable   = bool<br/>      rollback = bool<br/>    })<br/>  })</pre> | n/a | yes |
| <a name="input_elasticache_family"></a> [elasticache\_family](#input\_elasticache\_family) | The family of the ElastiCache parameter group | `string` | n/a | yes |
| <a name="input_elasticache_parameters"></a> [elasticache\_parameters](#input\_elasticache\_parameters) | The parameters for the ElastiCache parameter group | <pre>map(object({<br/>    value = string<br/>  }))</pre> | n/a | yes |
| <a name="input_elasticache_replication_group"></a> [elasticache\_replication\_group](#input\_elasticache\_replication\_group) | The ElastiCache replication group configuration | <pre>object({<br/>    replication_group_description = string<br/>    apply_immediately             = bool<br/>    at_rest_encryption_enabled    = bool<br/>    auth_token_update_strategy    = string<br/>    auto_minor_version_upgrade    = bool<br/>    engine                        = string<br/>    engine_version                = string<br/>    ip_discovery                  = string<br/>    maintenance_window            = string<br/>    multi_az_enabled              = bool<br/>    network_type                  = string<br/>    num_cache_clusters            = number<br/>    node_type                     = string<br/>    port                          = number<br/>    transit_encryption_enabled    = bool<br/>    transit_encryption_mode       = string<br/>    automatic_failover_enabled    = bool<br/>  })</pre> | n/a | yes |
| <a name="input_health_check"></a> [health\_check](#input\_health\_check) | Health check settings for the target groups | <pre>object({<br/>    healthy_threshold   = number<br/>    unhealthy_threshold = number<br/>    interval            = number<br/>    timeout             = number<br/>    path                = string<br/>    matcher             = string<br/>    port                = string<br/>    protocol            = string<br/>  })</pre> | n/a | yes |
| <a name="input_http_listener"></a> [http\_listener](#input\_http\_listener) | HTTP listener for the ALB | <pre>object({<br/>    port                = number<br/>    protocol            = string<br/>    default_action_type = string<br/>    redirect = object({<br/>      protocol    = string<br/>      port        = number<br/>      status_code = string<br/>    })<br/>  })</pre> | n/a | yes |
| <a name="input_https_listener"></a> [https\_listener](#input\_https\_listener) | HTTPS listener for the ALB | <pre>object({<br/>    port                = number<br/>    protocol            = string<br/>    ssl_policy          = string<br/>    default_action_type = string<br/>  })</pre> | n/a | yes |
| <a name="input_image_tag_parameters"></a> [image\_tag\_parameters](#input\_image\_tag\_parameters) | Image tag parameters keyed by name. | <pre>map(object({<br/>    name = string<br/>  }))</pre> | n/a | yes |
| <a name="input_interface_endpoints"></a> [interface\_endpoints](#input\_interface\_endpoints) | A map of VPC endpoints to create | `list(string)` | n/a | yes |
| <a name="input_kms_keys"></a> [kms\_keys](#input\_kms\_keys) | A map of KMS keys to create | <pre>map(object({<br/>    description             = string<br/>    deletion_window_in_days = number<br/>    enable_key_rotation     = bool<br/>    is_enabled              = bool<br/>    actions                 = optional(list(string))<br/>    allow_cloudwatch_logs   = optional(bool, false)<br/>    allow_cloudwatch_alarms = optional(bool, false)<br/>    allow_secrets_manage    = optional(bool, false)<br/>    allow_rds_use           = optional(bool, false)<br/>    allow_redis_use         = optional(bool, false)<br/>  }))</pre> | n/a | yes |
| <a name="input_listener_rules"></a> [listener\_rules](#input\_listener\_rules) | Map of listener rules | <pre>map(object({<br/>    priority           = number<br/>    blue_target_group  = string<br/>    green_target_group = string<br/>    host               = string<br/>  }))</pre> | n/a | yes |
| <a name="input_main_sqs_queue"></a> [main\_sqs\_queue](#input\_main\_sqs\_queue) | The main SQS queue settings | <pre>object({<br/>    fifo_queue                 = bool<br/>    message_retention_seconds  = number<br/>    visibility_timeout_seconds = number<br/>  })</pre> | n/a | yes |
| <a name="input_managed_rule_groups"></a> [managed\_rule\_groups](#input\_managed\_rule\_groups) | List of WAF rules to apply | <pre>map(object({<br/>    priority    = number<br/>    vendor_name = string<br/>  }))</pre> | n/a | yes |
| <a name="input_project_settings"></a> [project\_settings](#input\_project\_settings) | The Project setting for the url-shortner | <pre>object({<br/>    aws_region                 = string<br/>    github_org                 = string<br/>    project_name               = string<br/>    github_repo                = string<br/>    environment                = string<br/>    github_repository_id       = string<br/>    github_repository_owner_id = string<br/>  })</pre> | n/a | yes |
| <a name="input_rds_alarm"></a> [rds\_alarm](#input\_rds\_alarm) | Configuration for the RDS CloudWatch alarm | <pre>object({<br/>    comparison_operator = string<br/>    evaluation_periods  = number<br/>    metric_name         = string<br/>    namespace           = string<br/>    period              = number<br/>    statistic           = string<br/>    threshold           = number<br/>    actions_enabled     = bool<br/>    datapoints_to_alarm = number<br/>    treat_missing_data  = string<br/>  })</pre> | n/a | yes |
| <a name="input_records"></a> [records](#input\_records) | Map of DNS records | <pre>map(object({<br/>    name = string<br/>    type = string<br/>  }))</pre> | n/a | yes |
| <a name="input_s3_access_logs_setting"></a> [s3\_access\_logs\_setting](#input\_s3\_access\_logs\_setting) | Settings for the S3 access logs bucket | <pre>object({<br/>    s3_bucket = object({<br/>      force_destroy = bool<br/>    })<br/>    sse_encrytption = object({<br/>      sse_algorithm = string<br/>    })<br/>    lifecycle = object({<br/>      id                                     = string<br/>      status                                 = string<br/>      noncurrent_days                        = number<br/>      newer_noncurrent_versions              = number<br/>      abort_incomplete_multipart_upload_days = number<br/>      expiration_days                        = number<br/>      transition_default_minimum_object_size = string<br/>    })<br/>  })</pre> | n/a | yes |
| <a name="input_security_groups"></a> [security\_groups](#input\_security\_groups) | The security groups for the ecs-shortner project | <pre>map(object({<br/>    description = string<br/>    s3_egress   = optional(bool, false)<br/>  }))</pre> | n/a | yes |
| <a name="input_sg_flows"></a> [sg\_flows](#input\_sg\_flows) | TCP flows between security groups, keyed by flow name. | <pre>map(object({<br/>    from = string<br/>    to   = string<br/>    port = number<br/>  }))</pre> | n/a | yes |
| <a name="input_subnet_settings"></a> [subnet\_settings](#input\_subnet\_settings) | Subnet settings for the ecs-url-shortner | <pre>map(object({<br/>    availability_zone       = string<br/>    cidr_block              = string<br/>    map_public_ip_on_launch = bool<br/>    is_public               = bool<br/>  }))</pre> | n/a | yes |
| <a name="input_target_group_name_prefix"></a> [target\_group\_name\_prefix](#input\_target\_group\_name\_prefix) | Prefix for the target group names | `string` | n/a | yes |
| <a name="input_target_groups"></a> [target\_groups](#input\_target\_groups) | Target groups for the ALB | <pre>map(object({<br/>    port                              = number<br/>    protocol                          = string<br/>    target_type                       = string<br/>    ip_address_type                   = string<br/>    deregistration_delay              = number<br/>    load_balancing_algorithm_type     = string<br/>    load_balancing_cross_zone_enabled = bool<br/>  }))</pre> | n/a | yes |
| <a name="input_test_listener"></a> [test\_listener](#input\_test\_listener) | Test listener rule | <pre>object({<br/>    port                = number<br/>    protocol            = string<br/>    ssl_policy          = string<br/>    default_action_type = string<br/>  })</pre> | n/a | yes |
| <a name="input_vpc_flow_log_settings"></a> [vpc\_flow\_log\_settings](#input\_vpc\_flow\_log\_settings) | VPC flow log settings | <pre>object({<br/>    log_destination_type = string<br/>    traffic_type         = string<br/>  })</pre> | n/a | yes |
| <a name="input_vpc_flow_logs_cloudwatch_log_group"></a> [vpc\_flow\_logs\_cloudwatch\_log\_group](#input\_vpc\_flow\_logs\_cloudwatch\_log\_group) | Settings for the CloudWatch log group used by VPC flow logs | <pre>object({<br/>    name                        = string<br/>    retention_in_days           = number<br/>    deletion_protection_enabled = bool<br/>    log_group_class             = string<br/>  })</pre> | n/a | yes |
| <a name="input_vpc_settings"></a> [vpc\_settings](#input\_vpc\_settings) | Settings for the url\_shortner VPC | <pre>object({<br/>    cidr_block           = string<br/>    enable_dns_support   = bool<br/>    enable_dns_hostnames = bool<br/>  })</pre> | n/a | yes |
| <a name="input_waf_cloudwatch_logs"></a> [waf\_cloudwatch\_logs](#input\_waf\_cloudwatch\_logs) | Configuration for WAF CloudWatch logs | <pre>object({<br/>    log_retention_days = number<br/>  })</pre> | n/a | yes |

## Outputs

No outputs.
<!-- END_TF_DOCS -->
