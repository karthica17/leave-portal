provider "aws" {
  region = "ap-south-1"
}

data "aws_ssm_parameter" "ubuntu" {
  name = "/aws/service/canonical/ubuntu/server/24.04/stable/current/amd64/hvm/ebs-gp3/ami-id"
}

resource "aws_security_group" "sg" {
  name = "leave-portal-sg"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 5000
    to_port     = 5100
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "server" {
  for_each               = toset(["dev", "staging", "production"])
  ami                    = data.aws_ssm_parameter.ubuntu.value
  instance_type          = "t3.micro"
  key_name               = "leave-key"
  vpc_security_group_ids = [aws_security_group.sg.id]

  tags = {
    Name = "leave-${each.key}"
  }
}

output "server_ips" {
  value = { for name, s in aws_instance.server : name => s.public_ip }
}
