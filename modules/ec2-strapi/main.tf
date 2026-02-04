resource "tls_private_key" "this" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "local_sensitive_file" "pem" {
  filename        = var.private_key_path
  content         = tls_private_key.this.private_key_pem
  file_permission = "0400"
}

resource "aws_key_pair" "this" {
  key_name   = "${var.project_name}-key"
  public_key = tls_private_key.this.public_key_openssh
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

resource "aws_security_group" "this" {
  name        = "${var.project_name}-sg"
  description = "Allow SSH and Strapi"
  vpc_id      = var.vpc_id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_ingress_cidr]
  }

  ingress {
    description = "Strapi"
    from_port   = 1337
    to_port     = 1337
    protocol    = "tcp"
    cidr_blocks = [var.strapi_ingress_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "this" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [aws_security_group.this.id]
  key_name                    = aws_key_pair.this.key_name
  associate_public_ip_address = true

  root_block_device {
    volume_size = var.root_volume_size
    volume_type = "gp3"
  }

  user_data = <<-EOF
#!/bin/bash
set -e

export DEBIAN_FRONTEND=noninteractive
export NEEDRESTART_MODE=a

apt-get update -y
apt-get install -y curl git build-essential python3 make g++

# Node 20
curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
apt-get install -y nodejs
npm install -g yarn@1

# Swap (helps in small instances)
fallocate -l 4G /swapfile || true
chmod 600 /swapfile || true
mkswap /swapfile || true
swapon /swapfile || true

# Create Strapi app (quickstart uses sqlite)
cd /home/ubuntu
if [ ! -d "strapi-app" ]; then
  sudo -u ubuntu npx create-strapi-app@latest strapi-app --quickstart --skip-cloud
fi

# Run Strapi so it's accessible externally
cd /home/ubuntu/strapi-app
sudo -u ubuntu bash -c 'HOST=0.0.0.0 PORT=1337 nohup yarn develop > /home/ubuntu/strapi.log 2>&1 &'
EOF

  tags = { Name = "${var.project_name}-ec2" }

  depends_on = [local_sensitive_file.pem]
}
