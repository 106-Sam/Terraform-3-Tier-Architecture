
##### IAM ROLE for SSM 

resource "aws_iam_role" "ssm_role" {
  name = "ec2-ssm-session-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.ssm_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ssm_profile" {
  name = "ec2-ssm-instance-profile"
  role = aws_iam_role.ssm_role.name
}

##### Bastion Server 

resource "aws_instance" "bastion-ec2"{
    count = length(var.pub-sb-ids)

    ami = var.ami_id
    instance_type = "t3.micro"
    associate_public_ip_address = true
    subnet_id = var.pub-sb-ids[count.index]
    vpc_security_group_ids = [var.web-sg]    

    tags = {
      Name = "bastion-ec2-${count.index+1}"
    }

}

##### Web Server 

resource "aws_instance" "web-ec2"{
    count = length(var.web-sb-ids)

    ami = var.ami_id
    instance_type = "t3.micro"
    associate_public_ip_address = false
    subnet_id = var.web-sb-ids[count.index]
    vpc_security_group_ids = [var.web-sg]
    iam_instance_profile = aws_iam_instance_profile.ssm_profile.name
    

    tags = {
      Name = "web-ec2-${count.index+1}"
    }

}

