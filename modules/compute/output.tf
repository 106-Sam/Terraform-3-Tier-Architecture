output "site-url" {
  value = "http://${aws_lb.web.dns_name}"
}
output "web-instance-ID" {
  value = aws_instance.web-ec2[*].id
}
output "web-instance-private-IP" {
  value = aws_instance.web-ec2[*].private_ip
}
output "app-instance-ID" {
  value = aws_instance.app_ec2[*].id
}
output "app-instance-private-IP" {
  value = aws_instance.app_ec2[*].private_ip
}
# output "db-instance-ID"{
#     value = aws_instance.db-ec2[*].id
# }
# output "db-instance-private-IP"{
#     value = aws_instance.db-ec2[*].private_ip
# }