resource "aws_vpc" "vpc" {
  cidr_block = var.vpc_cidr
  tags = {
    Name = "vpc"
  }
}


# public/private subnets, internet gateway,  route tables, NAT gateways.

###### public subnets AZ ap-south-2a
resource "aws_subnet" "pub-sb" {
  count             = length(var.PubSubnet)
  vpc_id            = aws_vpc.vpc.id
  cidr_block        = var.PubSubnet[count.index]
  availability_zone = var.AZone[count.index]

  tags = {
    Name = "pub-sb-${count.index + 1}"
  }
  depends_on = [aws_vpc.vpc]
}

####### Private Web subnets
resource "aws_subnet" "web-sb" {
  count             = length(var.webcidr)
  vpc_id            = aws_vpc.vpc.id
  cidr_block        = var.webcidr[count.index]
  availability_zone = var.AZone[count.index]

  tags = {
    Name = "web-sb-${count.index + 1}"
  }
  depends_on = [aws_vpc.vpc]
}

####### Private App subnets
resource "aws_subnet" "app-sb" {
  count             = length(var.appcidr)
  vpc_id            = aws_vpc.vpc.id
  cidr_block        = var.appcidr[count.index]
  availability_zone = var.AZone[count.index]

  tags = {
    Name = "app-sb-${count.index + 1}"
  }
  depends_on = [aws_vpc.vpc]
}

######## Private DB subnets 
resource "aws_subnet" "db-sb" {
  count             = length(var.dbcidr)
  vpc_id            = aws_vpc.vpc.id
  cidr_block        = var.dbcidr[count.index]
  availability_zone = var.AZone[count.index]

  tags = {
    Name = "db-sb-${count.index + 1}"
  }
  depends_on = [aws_vpc.vpc]
}

########### Internet Gateway

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.vpc.id

  tags = {
    Name = "igw"
  }
}

########### NAT Gateway

resource "aws_eip" "nat-eip1" {
  domain = "vpc"

  tags = {
    Name = "nat-eip"
  }
  depends_on = [aws_internet_gateway.igw]
}

resource "aws_eip" "nat-eip2" {
  domain = "vpc"

  tags = {
    Name = "nat-eip2"
  }
  depends_on = [aws_internet_gateway.igw]
}

resource "aws_nat_gateway" "nat-gw1" {
  subnet_id     = aws_subnet.pub-sb[0].id
  allocation_id = aws_eip.nat-eip1.id

  tags = {
    Name = "nat-gw"
  }
  depends_on = [aws_eip.nat-eip1]
}

resource "aws_nat_gateway" "nat-gw2" {
  subnet_id     = aws_subnet.pub-sb[1].id
  allocation_id = aws_eip.nat-eip2.id

  tags = {
    Name = "nat-gw2"
  }
  depends_on = [aws_eip.nat-eip2]
}

########### Route Tables

resource "aws_route_table" "pub-rt" {
  vpc_id = aws_vpc.vpc.id

  route {
    cidr_block = var.anywhere_cidr
    gateway_id = aws_internet_gateway.igw.id
  }
  tags = {
    Name = "pub-rt"
  }
  depends_on = [aws_subnet.pub-sb, aws_internet_gateway.igw]
}

resource "aws_route_table" "pvt-rt1" {
  vpc_id = aws_vpc.vpc.id

  route {
    cidr_block     = var.anywhere_cidr
    nat_gateway_id = aws_nat_gateway.nat-gw1.id
  }
  tags = {
    Name = "pvt-rt1"
  }
  depends_on = [aws_subnet.web-sb[0], aws_nat_gateway.nat-gw1]

}

resource "aws_route_table" "pvt-rt2" {
  vpc_id = aws_vpc.vpc.id

  route {
    cidr_block     = var.anywhere_cidr
    nat_gateway_id = aws_nat_gateway.nat-gw2.id
  }
  tags = {
    Name = "pvt-rt2"
  }
  depends_on = [aws_subnet.web-sb[1], aws_nat_gateway.nat-gw2]

}

resource "aws_route_table" "db-rt" {
  vpc_id = aws_vpc.vpc.id

  tags = {
    Name = "db-rt"
  }
}

####### Route Table Associations

resource "aws_route_table_association" "pub-rt-assoc" {
  count          = length(var.PubSubnet)
  route_table_id = aws_route_table.pub-rt.id
  subnet_id      = aws_subnet.pub-sb[count.index].id

}

resource "aws_route_table_association" "pvt-rt1-assoc" {
  count          = 2
  route_table_id = aws_route_table.pvt-rt1.id
  subnet_id = [
    aws_subnet.web-sb[0].id,
    aws_subnet.app-sb[0].id
  ][count.index]
}

resource "aws_route_table_association" "pvt-rt2-assoc" {
  count          = 2
  route_table_id = aws_route_table.pvt-rt2.id
  subnet_id = [
    aws_subnet.web-sb[1].id,
    aws_subnet.app-sb[1].id
  ][count.index]
}

resource "aws_route_table_association" "db-rt-assoc" {
  count          = length(var.dbcidr)
  route_table_id = aws_route_table.db-rt.id
  subnet_id      = aws_subnet.db-sb[count.index].id
}
