resource "aws_vpc" "vpc"{
    cidr_block = var.vpc_cidr
    tags = {
        Name = "vpc"
    }
}


# public/private subnets, internet gateway,  route tables, NAT gateways.


# 2 Public Subnets 

resource "aws_subnet" "PubSubnet"{
    count = length(var.PubSubnet)
    vpc_id = aws_vpc.vpc.id
    cidr_block = var.PubSubnet[count.index]
    availability_zone = var.AZone[count.index]
    map_public_ip_on_launch = true    
    tags = {
        Name = "PubSubnet-${count.index + 1}"
    }
    depends_on = [aws_vpc.vpc]
}

# Internet Gateway
resource "aws_internet_gateway" "igw"{
    vpc_id = aws_vpc.vpc.id
    tags = {
        Name = "igw"
    }
}

# Public Route Table
resource "aws_route_table" "Public-rt"{
    vpc_id = aws_vpc.vpc.id

    route{
        cidr_block = var.anywhere_cidr
        gateway_id = aws_internet_gateway.igw.id
    }
    route{
        cidr_block = var.anywhere_cidr
        nat_gateway_id = aws_nat_gateway.nat_gw.id
    }
    tags = {
        Name = "Public-rt"
    }
    depends_on = [aws_internet_gateway.igw]
}

# Associate Public Route Table with Public Subnets
resource "aws_route_table_association" "public-rt-assoc"{
    count = length(var.PubSubnet)
    subnet_id = aws_subnet.PubSubnet[count.index].id
    route_table_id = aws_route_table.Public-rt.id
    depends_on = [aws_route_table.Public-rt]
}

######## Private Route Table for AZ1 (ap-south-2a)

# Private Route Table AZ1 (ap-south-2a)
resource "aws_route_table" "Pvt-rt-AZ1"{
    vpc_id = aws_vpc.vpc.id
    tags = {
        Name = "Pvt-rt-AZ1"
    }
    depends_on = [aws_vpc.vpc]
}

# Associate Private Route Table with Private Subnets
resource "aws_route_table_association" "priv-rt-assoc-web"{
    count = length(var.webcidr)
    subnet_id = aws_subnet.PvtSub-web[0].id
    route_table_id = aws_route_table.Pvt-rt-AZ1.id
}

resource "aws_route_table_association" "priv-rt-assoc-app"{
    count = length(var.appcidr)
    subnet_id = aws_subnet.PvtSub-app[0].id
    route_table_id = aws_route_table.Pvt-rt-AZ1.id
}

resource "aws_route_table_association" "priv-rt-assoc-db"{
    count = length(var.dbcidr)
    subnet_id = aws_subnet.PvtSub-db[0].id
    route_table_id = aws_route_table.Pvt-rt-AZ1.id
}

####### NAT Gateways 

# Elastic IP for NAT Gateway A
resource "aws_eip" "nat_eip-A"{
    domain = "vpc"

    tags = {
        Name = "nat-eip-A"
    }
}

# NAT Gateway A
resource "aws_nat_gateway" "nat_gw"{
    subnet_id = aws_subnet.PubSubnet[0].id
    allocation_id = aws_eip.nat_eip-A.id
    tags = {
        Name = "nat-gw"
    }
    depends_on = [aws_internet_gateway.igw, aws_eip.nat_eip-A]
}

# Elastic IP for NAT Gateway B
resource "aws_eip" "nat_eip-B"{
    domain = "vpc"

    tags = {
        Name = "nat-eip-B"
    }
}

# NAT Gateway B
resource "aws_nat_gateway" "nat_gw1"{
    subnet_id = aws_subnet.PubSubnet[1].id
    allocation_id = aws_eip.nat_eip-B.id
    tags = {
        Name = "nat-gw1"
    }
    depends_on = [aws_internet_gateway.igw, aws_eip.nat_eip-B]
}

######### Web Server 

# 2 WEB Private Subnets
resource "aws_subnet" "PvtSub-web"{
    count = length(var.webcidr)
    vpc_id = aws_vpc.vpc.id
    cidr_block = var.webcidr[count.index]
    availability_zone = var.AZone[count.index]
    map_public_ip_on_launch = false
    tags = {
        Name = "PvtSub-web-${count.index + 1}"
    }
    depends_on = [aws_vpc.vpc]
}




####### Application Server

# 2 App Private Subnets
resource "aws_subnet" "PvtSub-app"{
    count = length(var.appcidr)
    vpc_id = aws_vpc.vpc.id
    cidr_block = var.appcidr[count.index]
    availability_zone = var.AZone[count.index]
    map_public_ip_on_launch = false
    tags = {
        Name = "PvtSub-app-${count.index + 1}"
    }
    depends_on = [aws_vpc.vpc]
}

# Private Route Table
resource "aws_route_table" "Pvt-rt-app"{
    vpc_id = aws_vpc.vpc.id
    tags = {
        Name = "Pvt-rt-app"
    }
    depends_on = [aws_vpc.vpc]
}

# Associate Private Route Table with Private Subnets
resource "aws_route_table_association" "priv-rt-assoc-app"{
    count = length(var.appcidr)
    subnet_id = aws_subnet.PvtSub-app[count.index].id
    route_table_id = aws_route_table.Pvt-rt-app.id
    depends_on = [aws_route_table.Pvt-rt-app]
}

###### DB Server

# 2 App Private Subnets
resource "aws_subnet" "PvtSub-db"{
    count = length(var.dbcidr)
    vpc_id = aws_vpc.vpc.id
    cidr_block = var.dbcidr[count.index]
    availability_zone = var.AZone[count.index]
    map_public_ip_on_launch = false
    tags = {
        Name = "PvtSub-db-${count.index + 1}"
    }
    depends_on = [aws_vpc.vpc]
}

# Private Route Table
resource "aws_route_table" "Pvt-rt-db"{
    vpc_id = aws_vpc.vpc.id
    tags = {
        Name = "Pvt-rt-db"
    }
    depends_on = [aws_vpc.vpc]
}

# Associate Private Route Table with Private Subnets
resource "aws_route_table_association" "priv-rt-assoc-db"{
    count = length(var.dbcidr)
    subnet_id = aws_subnet.PvtSub-db[count.index].id
    route_table_id = aws_route_table.Pvt-rt-db.id
    depends_on = [aws_route_table.Pvt-rt-db]
}
