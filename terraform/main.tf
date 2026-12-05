terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "eu-north-1"
}

resource "aws_key_pair" "lab" {
  key_name   = "lab-key"
  public_key = file("lab_key.pub")
}

resource "aws_security_group" "lab" {
  name        = "lab-sg"
  description = "Security group du lab Ansible Terraform"

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Trafic interne entre les VM"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    self        = true
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

locals {
  vms = ["ansible-controller", "node1", "node2"]
}

resource "aws_instance" "vm" {
  for_each                    = toset(local.vms)
  ami                         = "ami-018084e3ec3fb333f"
  instance_type               = "t3.micro"
  key_name                    = aws_key_pair.lab.key_name
  vpc_security_group_ids      = [aws_security_group.lab.id]
  associate_public_ip_address = true

  tags = {
    Name = each.key
  }
}

output "ips" {
  value = {
    for name, vm in aws_instance.vm : name => {
      public  = vm.public_ip
      private = vm.private_ip
    }
  }
}
