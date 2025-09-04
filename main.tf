# Create a VPC
resource "aws_vpc" "vpc" {
  cidr_block = var.cidr_block # reference the variable we created in variables.tf
}

# Create two subnets in the VPC
resource "aws_subnet" "sub1" {
  vpc_id                  = aws_vpc.vpc.id # reference the VPC we created
  cidr_block              = "10.0.0.0/24"  # specify the CIDR block for the subnet we chose 16 for VPC so we can use 24 for subnet
  availability_zone       = "us-east-1a"   # specify the availability zone
  map_public_ip_on_launch = true           # make the subnet public 
}

resource "aws_subnet" "sub2" {
  vpc_id                  = aws_vpc.vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1b"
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


# Security Group
# A security group acts as a virtual firewall for your instance to control inbound and outbound traffic.
resource "aws_security_group" "sg" {
  name        = "terraform-sg"
  description = "Allow SSH and all outbound traffic"
  vpc_id      = aws_vpc.vpc.id

  # Allow inbound HTTP and SSH traffic from anywhere
  ingress {
    description = "HTTP from VPC"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SSH from VPC"
    from_port   = 22
    to_port     = 22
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
    Name = "terraform-sg"
  }
}

# Create a S3 bucket
# Name should be globally unique
resource "aws_s3_bucket" "bucket" {
  bucket = var.bucket_name # reference the variable we created in variables.tf
}

# Enable acl for the S3 bucket
# WHy do we need to enable acl for the S3 bucket?
# Because by default, S3 buckets are private. Enabling acl allows us to set permissions
# resource "aws_s3_bucket_acl" "bucket_acl" {
#   depends_on = [
#     aws_s3_bucket.bucket
#   ]
#   bucket = aws_s3_bucket.bucket.id
#   acl    = "public-read"
# }

# EC2 Instances
resource "aws_instance" "server1" {
  ami                    = "ami-0a716d3f3b16d290c"
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.sub1.id
  vpc_security_group_ids = [aws_security_group.sg.id]
  user_data_base64       = base64encode(file("setup.sh")) # reference the setup.sh file we created

  tags = {
    Name = "Server1"
  }
}

resource "aws_instance" "server2" {
  ami                    = "ami-0a716d3f3b16d290c"
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.sub2.id
  vpc_security_group_ids = [aws_security_group.sg.id]
  user_data_base64       = base64encode(file("setup2.sh")) # reference the setup.sh file we created

  tags = {
    Name = "Server2"
  }
}

# Create a load balancer to distribute traffic between the two instances
resource "aws_lb" "alb" {
  name               = "terraform-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.sg.id]
  subnets            = [aws_subnet.sub1.id, aws_subnet.sub2.id]

}

# Create a target group for the load balancer
# WHy do we need a target group?
# Because a target group is used to route requests to one or more registered targets (EC2 instances, IP addresses, or Lambda functions).
resource "aws_lb_target_group" "tg" {
  name     = "terraform-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.vpc.id

  health_check {
    path                = "/"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 5
    unhealthy_threshold = 2
    matcher             = "200"
  }
}

# Target group attachment
resource "aws_lb_target_group_attachment" "tga1" {
  target_group_arn = aws_lb_target_group.tg.arn
  target_id        = aws_instance.server1.id
  port             = 80
}

resource "aws_lb_target_group_attachment" "tga2" {
  target_group_arn = aws_lb_target_group.tg.arn
  target_id        = aws_instance.server2.id
  port             = 80
}

# Create a listener for the load balancer
# A listener is a process that checks for connection requests.
# It is configured with a protocol and a port for front-end (client to load balancer connection)
# and a protocol and port for back-end (load balancer to target connection).
resource "aws_lb_listener" "listener" {
  load_balancer_arn = aws_lb.alb.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tg.arn
  }
}

# Output the DNS name of the load balancer on console
output "load_balancer_dns" {
  value = aws_lb.alb.dns_name
}
