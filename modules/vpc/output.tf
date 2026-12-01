output "VPC-ID"{
    value = aws_vpc.vpc.id
}
output "pub-sb-ids"{
    value = aws_subnet.pub-sb[*].id
}
output "web-sb-ids"{
    value = aws_subnet.web-sb[*].id
}
output "app-sb-ids"{
    value = aws_subnet.app-sb[*].id
}
output "db-sb-ids"{
    value = aws_subnet.db-sb[*].id
}