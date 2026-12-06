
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

resource "aws_iam_role" "app_role" {
  name = "ec2-app-ssm-secret-role"

  assume_role_policy = aws_iam_role.ssm_role.assume_role_policy
}

resource "aws_iam_role_policy_attachment" "app_ssm_core" {
  role       = aws_iam_role.app_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy" "app_secret_read" {
  name = "read-rds-credentials"
  role = aws_iam_role.app_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["secretsmanager:GetSecretValue"]
      Resource = aws_secretsmanager_secret.rds-secret.arn
    }]
  })
}

resource "aws_iam_instance_profile" "app_profile" {
  name = "ec2-app-instance-profile"
  role = aws_iam_role.app_role.name
}

##### Web Server 

resource "aws_instance" "web-ec2" {
  count = length(var.web-sb-ids)

  ami                         = var.ami_id
  instance_type               = "t3.micro"
  associate_public_ip_address = false
  subnet_id                   = var.web-sb-ids[count.index]
  vpc_security_group_ids      = [var.web-sg]
  iam_instance_profile        = aws_iam_instance_profile.ssm_profile.name
  user_data_replace_on_change = true
  user_data = templatefile("${path.module}/scripts/web-user-data.sh.tftpl", {
    nginx_config = templatefile("${path.module}/scripts/nginx.conf.tftpl", {
      app_ips = aws_instance.app_ec2[*].private_ip
    })
  })

  tags = {
    Name = "web-ec2-${count.index + 1}"
  }
}
##### App Server 

resource "aws_instance" "app_ec2" {
  count = length(var.app-sb-ids)

  ami                         = var.ami_id
  instance_type               = "t3.micro"
  associate_public_ip_address = false
  subnet_id                   = var.app-sb-ids[count.index]
  vpc_security_group_ids      = [var.app-sg]
  iam_instance_profile        = aws_iam_instance_profile.app_profile.name
  user_data_replace_on_change = true
  user_data = templatefile("${path.module}/scripts/app-user-data.sh.tftpl", {
    app_source   = file("${path.module}/scripts/app.py")
    requirements = file("${path.module}/scripts/requirements.txt")
    aws_region   = var.aws_region
    db_host      = aws_db_instance.rds_instance.address
    db_name      = aws_db_instance.rds_instance.db_name
    secret_arn   = aws_secretsmanager_secret.rds-secret.arn
  })
  depends_on = [aws_iam_role_policy.app_secret_read]

  tags = {
    Name = "app-ec2-${count.index + 1}"
  }

}

##### AWS Secret

resource "aws_secretsmanager_secret" "rds-secret" {
  name_prefix = "rds-secret-"
  description = "RDS Secret for database"
}

resource "random_password" "rds_password" {
  length           = 20
  special          = true
  override_special = "!#$%&*+-=?^_{}[]"
}

resource "aws_secretsmanager_secret_version" "rds-secret-version" {
  secret_id = aws_secretsmanager_secret.rds-secret.id
  secret_string = jsonencode({
    username = "admin"
    password = random_password.rds_password.result
  })
}

locals {
  rds-secret = jsondecode(aws_secretsmanager_secret_version.rds-secret-version.secret_string)
}

##### RDS Instance 

resource "aws_db_subnet_group" "rds_subnets" {
  name       = "rds-subnet-group"
  subnet_ids = var.db-sb-ids

  tags = {
    Name = "rds-subnet-group"
  }
}

resource "aws_db_instance" "rds_instance" {
  allocated_storage      = 10
  db_name                = "appdb"
  engine                 = "mysql"
  engine_version         = "8.0"
  instance_class         = "db.t3.micro"
  username               = local.rds-secret.username
  password               = local.rds-secret.password
  parameter_group_name   = "default.mysql8.0"
  db_subnet_group_name   = aws_db_subnet_group.rds_subnets.name
  vpc_security_group_ids = [var.db-sg]
  publicly_accessible    = false
  skip_final_snapshot    = true
}

resource "aws_lb" "web" {
  name               = "three-tier-web"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [var.alb-sg]
  subnets            = var.pub-sb-ids

  tags = {
    Name = "three-tier-web"
  }
}

resource "aws_lb_target_group" "web" {
  name        = "three-tier-web"
  port        = 80
  protocol    = "HTTP"
  target_type = "instance"
  vpc_id      = var.vpc_id

  health_check {
    path                = "/health"
    matcher             = "200"
    healthy_threshold   = 2
    unhealthy_threshold = 3
    timeout             = 5
    interval            = 30
  }
}

resource "aws_lb_target_group_attachment" "web" {
  count            = length(aws_instance.web-ec2)
  target_group_arn = aws_lb_target_group.web.arn
  target_id        = aws_instance.web-ec2[count.index].id
  port             = 80
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.web.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web.arn
  }
}