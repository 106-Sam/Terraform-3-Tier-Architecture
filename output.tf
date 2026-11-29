output "VPC-ID"{
    value = module.vpc.VPC-ID
}
output "web-sg-ID"{
    value = module.security_groups.web-sg-ID
}
output "app-sg-ID"{
    value = module.security_groups.app-sg-ID
}
output "db-sg-ID"{
    value = module.security_groups.db-sg-ID
}
 