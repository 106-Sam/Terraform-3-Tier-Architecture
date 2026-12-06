## VPC ID 
output "VPC-ID" {
  value = module.vpc.VPC-ID
}

### Subnet IDS
# output "pub-sb-ID"{
#     value = module.vpc.pub-sb-ids
# }
# output "web-sb-ID" {
#     value = module.vpc.web-sb-ids
# }
# output "app-sb-ID"{
#     value = module.vpc.app-sb-ids
# }
# output "db-sb-ID"{
#     value = module.vpc.db-sb-ids
# }

### Security Group IDs
# output "pub-sg-ID"{
#     value = module.security_groups.pub-sg-ID
# }
# output "web-sg-ID"{
#     value = module.security_groups.web-sg-ID
# }
# output "app-sg-ID"{
#     value = module.security_groups.app-sg-ID
# }
# output "db-sg-ID"{
#     value = module.security_groups.db-sg-ID
# }

### Website URL
output "site-url" {
  value = module.compute.site-url
}
output "web-instance-private-IP" {
  value = module.compute.web-instance-private-IP
}
output "web-instance-ID" {
  value = module.compute.web-instance-ID
}
output "app-instance-private-IP" {
  value = module.compute.app-instance-private-IP
}
output "app-instance-ID" {
  value = module.compute.app-instance-ID
}
# output "db-instance-private-IP"{
#     value = module.compute.db-instance-private-IP
# }
# output "db-instance-ID"{
#     value = module.compute.db-instance-ID
# }


 