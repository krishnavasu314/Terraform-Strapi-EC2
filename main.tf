provider "aws" {
  region = var.aws_region
}

module "network" {
  source             = "./modules/network"
  project_name       = var.project_name
  vpc_cidr           = var.vpc_cidr
  public_subnet_cidr = var.public_subnet_cidr
  az                 = var.az
}

module "ec2_strapi" {
  source           = "./modules/ec2-strapi"
  project_name     = var.project_name
  vpc_id           = module.network.vpc_id
  subnet_id        = module.network.public_subnet_id
  instance_type    = var.instance_type
  root_volume_size = var.root_volume_size

  # where pem should be saved locally
  private_key_path = "./.secrets/${var.project_name}.pem"

  ssh_ingress_cidr    = var.ssh_ingress_cidr
  strapi_ingress_cidr = var.strapi_ingress_cidr
}
