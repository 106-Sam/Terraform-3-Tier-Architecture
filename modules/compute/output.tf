output "web-instance-ID"{
    value = aws_instance.web-ec2[*].id
}