provider "aws" {
  profile = var.aws_profile
  region  = var.aws_region
}

# creating s3 bucket
# resource "aws_s3_bucket" "remotetf"{
#    bucket = var.s3_bucket
#    tags = {
#        Name = "remotetf"
#    }
# }

# backend for remote S3 tfstate file
terraform {
  backend "s3" {
    bucket = "3-tier-app132"
    key    = "3-tier-app.tfstate"
    region = "ap-southeast-2"

  }
}

### VPC Modules

module "vpc" {
  source = "./modules/vpc/"

  vpc_cidr      = var.vpc-cidr
  PubSubnet     = var.PubSubnet
  AZone         = var.AZone
  webcidr       = var.webcidr
  appcidr       = var.appcidr
  dbcidr        = var.dbcidr
  anywhere_cidr = var.anywhere_cidr
}

### Security Groups Modules

module "security_groups" {
  source = "./modules/security_groups/"

  vpc_id        = module.vpc.VPC-ID
  anywhere_cidr = var.anywhere_cidr
}

##### EC2 Machines 
# aws ssm start-session --target <instanceID> --region <region> 

module "compute" {
  source = "./modules/compute/"

  aws_region = var.aws_region
  vpc_id     = module.vpc.VPC-ID
  alb-sg     = module.security_groups.alb-sg-ID
  pub-sb-ids = module.vpc.pub-sb-ids[*]
  web-sg     = module.security_groups.web-sg-ID
  web-sb-ids = module.vpc.web-sb-ids[*]
  ami_id     = var.ami_id
  app-sg     = module.security_groups.app-sg-ID
  app-sb-ids = module.vpc.app-sb-ids[*]
  db-sg      = module.security_groups.db-sg-ID
  db-sb-ids  = module.vpc.db-sb-ids[*]
}

