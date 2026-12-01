resource "aws_security_group" "pub-sg"{
    vpc_id = var.vpc_id

    ingress {
        from_port = 22
        to_port = 22
        protocol = "tcp"
        cidr_blocks = [var.anywhere_cidr]
    }
    ingress {
        from_port = 80
        to_port = 80
        protocol = "tcp"
        cidr_blocks = [var.anywhere_cidr]
    }

}

resource "aws_security_group" "web-sg"{
    vpc_id = var.vpc_id

    ingress{
        from_port = 80
        to_port = 80
        protocol = "tcp"
        cidr_blocks = [var.anywhere_cidr]
    }
    egress{
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = [var.anywhere_cidr]
    }
    tags = {
        Name = "web-sg"
    }
}

resource "aws_security_group" "app-sg"{
    vpc_id = var.vpc_id
    ingress{
        from_port = 8080
        to_port = 8080
        protocol = "tcp"
        cidr_blocks = [
            var.webcidr[0], 
            var.webcidr[1]
            ]
    }
    tags = {
        Name = "app-sg"
    }
}

resource "aws_security_group" "db-sg"{
    vpc_id = var.vpc_id
    ingress{
        from_port = 3389
        to_port = 3389
        protocol = "tcp"
        cidr_blocks = [
            var.appcidr[0], 
            var.appcidr[1]
        ]
    }
    tags = {
        Name = "db-sg"
    }
}
