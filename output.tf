output "vpc_id" {
  value = module.vpc.vpc_id
}

output "public_subnet_ids" {
  value = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  value = module.vpc.private_subnet_ids
}


output "alb_security_group_id" {
  value = module.vpc.alb_security_group_id
}

output "ecs_security_group_id" {
  value = module.vpc.ecs_security_group_id
}

output "alb_dns_name" {
  value = module.alb.alb_dns_name
}

output "alb_arn" {
  value = module.alb.alb_arn
}
output "ecs_cluster_name" {
  value = module.ecs.cluster_name
}

output "ecs_cluster_id" {
  value = module.ecs.cluster_id
}

output "ecs_task_definition_arn" {
  value = module.ecs.task_definition_arn
}

output "ecs_service_name" {
  value = module.ecs.service_name
}
