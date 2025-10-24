provider "aws" {
  region = "eu-west-1"
}

data "aws_availability_zones" "available" {}

locals {
  azs = slice(data.aws_availability_zones.available.names, 0, 3)
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 4"

  name                  = "hive-alternat-vpc"
  cidr                  = "10.0.0.0/16"
  private_subnets       = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  public_subnets        = ["10.0.10.0/24", "10.0.11.0/24", "10.0.12.0/24"]
  azs                   = local.azs
  enable_nat_gateway    = false
}

data "aws_subnet" "subnet" {
  count = length(module.vpc.private_subnets)
  id    = module.vpc.private_subnets[count.index]
}

locals {
  vpc_az_maps = [
    for index, rt in module.vpc.private_route_table_ids
    : {
      az               = local.azs[index]
      route_table_ids  = [rt]
      public_subnet_id = module.vpc.public_subnets[index]
      private_subnet_ids = [module.vpc.private_subnets[index]]
    }
  ]
}

module "alternat" {
  source  = "chime/alternat/aws"
  version = "0.10.3"

  create_nat_gateways                = true
  ingress_security_group_cidr_blocks = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  vpc_az_maps                        = local.vpc_az_maps
  vpc_id                             = module.vpc.vpc_id
  enable_nat_restore                 = true

  lambda_package_type           = "Zip"
  lambda_function_architectures = ["arm64"]

  nat_instance_type        = "c6gn.medium"
  nat_instance_name_prefix = "hive-alternat-"

  enable_ssm              = true
  enable_cloudwatch_agent = true
}