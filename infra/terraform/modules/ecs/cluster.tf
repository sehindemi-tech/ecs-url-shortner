resource "aws_ecs_cluster" "this" {
  name = var.cluster_settings.name

  setting {
    name  = "containerInsights"
    value = "enabled"
  }
}
