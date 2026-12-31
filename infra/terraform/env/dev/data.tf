data "aws_ecr_repository" "this" {
  for_each = var.ecr_repositories

  name = each.value.name
}

data "aws_ssm_parameter" "this" {
  for_each = var.image_tag_parameters

  name = each.value.name
}
