# Available AZs in ap-south-1
data "aws_availability_zones" "available" {
  state = "available"
}

# VPC
resource "aws_vpc" "techfest_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "techfest-vpc"
  }
}

# Internet Gateway
resource "aws_internet_gateway" "techfest_igw" {
  vpc_id = aws_vpc.techfest_vpc.id

  tags = {
    Name = "techfest-igw"
  }
}

# Public Subnet 1 (AZ a)
resource "aws_subnet" "public_1" {
  vpc_id                  = aws_vpc.techfest_vpc.id
  cidr_block              = var.public_subnet_1_cidr
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name = "techfest-public-subnet-1"
  }
}

# Public Subnet 2 (AZ b)
resource "aws_subnet" "public_2" {
  vpc_id                  = aws_vpc.techfest_vpc.id
  cidr_block              = var.public_subnet_2_cidr
  availability_zone       = data.aws_availability_zones.available.names[1]
  map_public_ip_on_launch = true

  tags = {
    Name = "techfest-public-subnet-2"
  }
}

# Public Route Table
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.techfest_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.techfest_igw.id
  }

  tags = {
    Name = "techfest-public-rt"
  }
}

resource "aws_route_table_association" "public_1" {
  subnet_id      = aws_subnet.public_1.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "public_2" {
  subnet_id      = aws_subnet.public_2.id
  route_table_id = aws_route_table.public_rt.id
}

# Security Group for Load Balancer (ALB)
resource "aws_security_group" "alb_sg" {
  name        = "techfest-alb-sg"
  description = "Allow HTTP traffic to ALB"
  vpc_id      = aws_vpc.techfest_vpc.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "techfest-alb-sg"
  }
}

# Security Group for EC2 Web Servers
resource "aws_security_group" "web_sg" {
  name        = "techfest-web-sg"
  description = "Allow HTTP from ALB and SSH for Ansible"
  vpc_id      = aws_vpc.techfest_vpc.id

  ingress {
    description     = "HTTP from ALB"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_sg.id]
  }

  ingress {
    description = "SSH for Ansible"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["111.68.96.22/32"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "techfest-web-sg"
  }
}
