output "alb-sg-ID" {
  value = aws_security_group.alb-sg.id
}
output "web-sg-ID" {
  value = aws_security_group.web-sg.id
}
output "app-sg-ID" {
  value = aws_security_group.app-sg.id
}
output "db-sg-ID" {
  value = aws_security_group.db-sg.id
}