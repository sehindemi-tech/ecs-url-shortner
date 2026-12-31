# ecs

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

No modules.

## Resources

| Name | Type |
|------|------|
| [aws_ecs_cluster.this](https://registry.terraform.io/providers/hashicorp/aws/6.62.0/docs/resources/ecs_cluster) | resource |
| [aws_ecs_service.this](https://registry.terraform.io/providers/hashicorp/aws/6.62.0/docs/resources/ecs_service) | resource |
| [aws_ecs_service.worker](https://registry.terraform.io/providers/hashicorp/aws/6.62.0/docs/resources/ecs_service) | resource |
| [aws_ecs_task_definition.this](https://registry.terraform.io/providers/hashicorp/aws/6.62.0/docs/resources/ecs_task_definition) | resource |
| [aws_iam_role.ecs_execution](https://registry.terraform.io/providers/hashicorp/aws/6.62.0/docs/resources/iam_role) | resource |
| [aws_iam_role.ecs_infrastructure](https://registry.terraform.io/providers/hashicorp/aws/6.62.0/docs/resources/iam_role) | resource |
| [aws_iam_role.ecs_task](https://registry.terraform.io/providers/hashicorp/aws/6.62.0/docs/resources/iam_role) | resource |
| [aws_iam_role_policy.ecs_execution](https://registry.terraform.io/providers/hashicorp/aws/6.62.0/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy.ecs_task](https://registry.terraform.io/providers/hashicorp/aws/6.62.0/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy_attachment.ecs_infrastructure_attach](https://registry.terraform.io/providers/hashicorp/aws/6.62.0/docs/resources/iam_role_policy_attachment) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/6.62.0/docs/data-sources/caller_identity) | data source |
| [aws_iam_policy_document.ecs_infrastructure_assume_role](https://registry.terraform.io/providers/hashicorp/aws/6.62.0/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.ecs_task](https://registry.terraform.io/providers/hashicorp/aws/6.62.0/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.ecs_task_assume](https://registry.terraform.io/providers/hashicorp/aws/6.62.0/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.execution](https://registry.terraform.io/providers/hashicorp/aws/6.62.0/docs/data-sources/iam_policy_document) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_cluster_settings"></a> [cluster\_settings](#input\_cluster\_settings) | Settings for the ECS cluster | <pre>object({<br/>    name = string<br/>  })</pre> | n/a | yes |
| <a name="input_ecs_worker_service"></a> [ecs\_worker\_service](#input\_ecs\_worker\_service) | Configuration for the ECS worker service | <pre>object({<br/>    desired_count                      = number<br/>    launch_type                        = string<br/>    deployment_minimum_healthy_percent = number<br/>    deployment_maximum_percent         = number<br/>    deployment_circuit_breaker = object({<br/>      enable   = bool<br/>      rollback = bool<br/>    })<br/>    network_configuration = object({<br/>      private_subnets    = list(string)<br/>      security_group_ids = list(string)<br/>    })<br/>  })</pre> | n/a | yes |
| <a name="input_execution_roles"></a> [execution\_roles](#input\_execution\_roles) | Execution role inputs keyed by service name. | <pre>map(object({<br/>    ecr_repository_arn = string<br/>    log_group_arn      = string<br/>    secret_arn         = list(string)<br/>    secrets_kms_arn    = string<br/>  }))</pre> | n/a | yes |
| <a name="input_load_balanced_services"></a> [load\_balanced\_services](#input\_load\_balanced\_services) | Load balanced service settings keyed by service name. | <pre>map(object({<br/>    # alarm_names = list(string)<br/>    desired_count                     = number<br/>    health_check_grace_period_seconds = number<br/>    launch_type                       = string<br/>    availability_zone_rebalancing     = string<br/><br/>    deployment_controller = object({<br/>      type = string<br/>    })<br/><br/>    deployment_configuration = object({<br/>      strategy             = string<br/>      bake_time_in_minutes = number<br/>      linear_configuration = object({<br/>        step_percent              = number<br/>        step_bake_time_in_minutes = number<br/>      })<br/>    })<br/><br/>    load_balancer = object({<br/>      target_group_arn = string<br/>      container_name   = string<br/>      container_port   = number<br/>      advanced_configuration = object({<br/>        alternate_target_group_arn = string<br/>        production_listener_rule   = string<br/>        test_listener_rule         = string<br/>      })<br/>    })<br/><br/>    network_configuration = object({<br/>      private_subnets    = list(string)<br/>      security_group_ids = list(string)<br/>      assign_public_ip   = bool<br/>    })<br/>  }))</pre> | n/a | yes |
| <a name="input_project_settings"></a> [project\_settings](#input\_project\_settings) | The Project setting for the url-shortner | <pre>object({<br/>    aws_region                 = string<br/>    github_org                 = string<br/>    project_name               = string<br/>    github_repo                = string<br/>    environment                = string<br/>    github_repository_id       = string<br/>    github_repository_owner_id = string<br/>  })</pre> | n/a | yes |
| <a name="input_task_definitions"></a> [task\_definitions](#input\_task\_definitions) | Task definition settings keyed by service name. | <pre>map(object({<br/>    cpu                      = string<br/>    memory                   = string<br/>    network_mode             = string<br/>    requires_compatibilities = list(string)<br/>    container_port           = optional(number)<br/>    image_repository_url     = string<br/>    image_tag                = string<br/>    log_group_name           = string<br/>    environment_variables    = map(string)<br/>    secrets                  = map(string)<br/>  }))</pre> | n/a | yes |
| <a name="input_task_roles"></a> [task\_roles](#input\_task\_roles) | Task roles keyed by service name. | <pre>map(object({<br/>    sqs_actions   = list(string)<br/>    sqs_queue_arn = string<br/>    kms_actions   = list(string)<br/>    sqs_kms_arn   = string<br/>  }))</pre> | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_execution_role_arns"></a> [execution\_role\_arns](#output\_execution\_role\_arns) | Execution role ARNs keyed by service name. |
| <a name="output_task_role_arns"></a> [task\_role\_arns](#output\_task\_role\_arns) | Task role ARNs keyed by service name. |
<!-- END_TF_DOCS -->
