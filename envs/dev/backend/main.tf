locals {
  name     = "${var.project}-${var.environment}"
  app_port = 8080
}

module "network" {
  source = "../../../modules/network"

  name = local.name
}

module "security" {
  source = "../../../modules/security"

  name     = local.name
  vpc_id   = module.network.vpc_id
  app_port = local.app_port
}

module "ecr" {
  source = "../../../modules/ecr"

  repository_name = "${local.name}-be"
}

module "rds" {
  source = "../../../modules/rds"

  name              = local.name
  subnet_ids        = module.network.private_subnet_ids
  security_group_id = module.security.rds_sg_id
  db_name           = var.db_name
  db_username       = var.db_username
  db_password       = var.db_password
  instance_class    = var.db_instance_class
}

module "alb" {
  source = "../../../modules/alb"

  name              = local.name
  vpc_id            = module.network.vpc_id
  subnet_ids        = module.network.public_subnet_ids
  security_group_id = module.security.alb_sg_id
  app_port          = local.app_port
}

module "ecs" {
  source = "../../../modules/ecs"

  name              = local.name
  image             = "${module.ecr.repository_url}:latest"
  app_port          = local.app_port
  subnet_ids        = module.network.public_subnet_ids
  security_group_id = module.security.ecs_sg_id
  target_group_arn  = module.alb.target_group_arn
  cpu               = var.ecs_cpu
  memory            = var.ecs_memory
  desired_count     = var.ecs_desired_count

  environment_variables = {
    SPRING_DATASOURCE_URL      = "jdbc:mysql://${module.rds.address}:3306/${var.db_name}?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true"
    SPRING_DATASOURCE_USERNAME = var.db_username
    SPRING_DATASOURCE_PASSWORD = var.db_password
    JWT_SECRET                 = var.jwt_secret
  }
}
