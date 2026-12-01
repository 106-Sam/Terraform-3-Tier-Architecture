## VPC ID 
output "VPC-ID"{
    value = module.vpc.VPC-ID
}

### Subnet IDS
output "pub-sb-ID"{
    value = module.vpc.pub-sb-ids
}
output "web-sb-ID" {
    value = module.vpc.web-sb-ids
}
output "app-sb-ID"{
    value = module.vpc.app-sb-ids
}
output "db-sb-ID"{
    value = module.vpc.db-sb-ids
}

### Security Group IDs
output "web-sg-ID"{
    value = module.security_groups.web-sg-ID
}
output "app-sg-ID"{
    value = module.security_groups.app-sg-ID
}
output "db-sg-ID"{
    value = module.security_groups.db-sg-ID
}

### EC2 Instance IDs
output "web-instance-ID"{
    value = module.compute.web-instance-ID
}

 