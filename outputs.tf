output "ecr_repository_url" {
  value = module.ecr.repository_url
}

output "ecs_service_dns" {
  value = module.ecs.service_public_dns
}
