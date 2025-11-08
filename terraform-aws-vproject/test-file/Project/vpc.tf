terraform {
  required_providers {
    aws = {
        source = "hashicorp/aws"
        version = "5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}
resource "aws_vpc" "main" {
  cidr_block = var.vpc_cidr
  tags = merge(
    var.common_tags,
    {
      Name = lookup(var.resource_tags, "vpc", "main_vpc")
    }
  )
}

resource "aws_subnet" "pub-subnet1" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.pub_subnet1_cidr
  availability_zone = "us-west-2a"
  tags = merge(
    var.common_tags,
    {
      Name = lookup(var.resource_tags, "pub_subnet1", "pub_subnet1")
      Type = "Public"
    }
  )
}

resource "aws_subnet" "pub-subnet2" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.pub_subnet2_cidr
  availability_zone = "us-west-2b"
  tags = merge(
    var.common_tags,
    {
      Name = lookup(var.resource_tags, "pub_subnet2", "pub_subnet2")
      Type = "Public"
    }
  )
}

resource "aws_subnet" "priv-subnet1" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.priv_subnet1_cidr
  availability_zone = "us-west-2a"
  tags = merge(
    var.common_tags,
    {
      Name = lookup(var.resource_tags, "priv_subnet1", "priv_subnet1")
      Type = "Private"
    }
  )
}

resource "aws_subnet" "priv-subnet2" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.priv_subnet2_cidr
  availability_zone = "us-west-2b"
  tags = merge(
    var.common_tags,
    {
      Name = lookup(var.resource_tags, "priv_subnet2", "priv_subnet2")
      Type = "Private"
    }
  )
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
  tags = merge(
    var.common_tags,
    {
      Name = lookup(var.resource_tags, "igw", "main_igw")
    }
  )
}

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.main.id
  tags = merge(
    var.common_tags,
    {
      Name = lookup(var.resource_tags, "public_rt", "public_rt")
    }
  )
}
resource "aws_route" "default_route" {
  route_table_id         = aws_route_table.public_rt.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw.id
}
resource "aws_route_table_association" "a_subnet1" {
  subnet_id      = aws_subnet.pub-subnet1.id
  route_table_id = aws_route_table.public_rt.id
}
resource "aws_route_table_association" "a_subnet2" {
  subnet_id      = aws_subnet.pub-subnet2.id
  route_table_id = aws_route_table.public_rt.id
}