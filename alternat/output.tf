output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "subnet_ids" {
  description = "Subnet IDs needed for Hive"
  value       = concat(module.vpc.private_subnets, module.vpc.public_subnets)
}