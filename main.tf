# Create a VPC
resource "aws_vpc" "vpc" { 
    cidr_block = var.cidr_block # reference the variable we created in variables.tf
  
}

# Create two subnets in the VPC
resource "aws_subnet" "sub1" {
    vpc_id            = aws_vpc.vpc.id # reference the VPC we created
    cidr_block        = "10.0.0.0/24" # specify the CIDR block for the subnet we chose 16 for VPC so we can use 24 for subnet
    availability_zone = "us-east-1a" # specify the availability zone
    map_public_ip_on_launch = true # make the subnet public 
}

resource "aws_subnet" "sub2" {
    vpc_id            = aws_vpc.vpc.id
    cidr_block        = "10.0.1.0/24"
    availability_zone = "us-east-1b"
    map_public_ip_on_launch = true
}

# Create an Internet Gateway
resource "aws_internet_gateway" "igw" {
    vpc_id = aws_vpc.vpc.id
}

# We have to define route table and route to attach the internet gateway to the subnets.
# A Route table contains a set of rules, called routes, that are used to determine where network traffic from your subnet or gateway is directed.
resource "aws_route_table" "rt" {
    vpc_id = aws_vpc.vpc.id
    
    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.igw.id
    }
} 

# Associate the route table with the subnets
# Why do we need to associate the route table with the subnets?
# Because a route table can be associated with multiple subnets, but a subnet can only be associated with one route table.
resource "aws_route_table_association" "rta" {
    subnet_id      = aws_subnet.sub1.id
    route_table_id = aws_route_table.rt.id
}

resource "aws_route_table_association" "rta2" {
    subnet_id      = aws_subnet.sub2.id
    route_table_id = aws_route_table.rt.id
}