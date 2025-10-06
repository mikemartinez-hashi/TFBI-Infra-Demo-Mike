terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 4.0"
    }
    hcp = {
      source  = "hashicorp/hcp"
      version = "~> 0.105.0"
    }
    vault = {
      source  = "hashicorp/vault"
      version = "~> 4.8.0"
    }
  }
}

provider "aws" {
  region = var.region
}

# Data source for HCP Vault secrets
data "hcp_vault_secrets_secret" "garfana_api_TFC_token" {
  app_name    = "linux-websever-demo"
  secret_name = "garfana_api_TFC_token"

}

# output "garfana_api_TFC_token" {
#   value     = data.hcp_vault_secrets_secret.garfana_api_TFC_token.secret_value
#   ephemeral = true
# }


# Create an EC2 Instance
resource "aws_instance" "tfbi_server" {
  ami           = data.aws_ami.amazon_linux_2.id
  instance_type = var.instance_type

  key_name = var.key_name
  security_groups = [
    aws_security_group.tfbi_infra_sg.name
  ]

  tags = {
    Name        = "${var.server}-${var.environment}"
    Type        = var.demo
    Environment = var.environment
    Owner       = var.owner

  }

  user_data = templatefile("${path.module}/user_data.sh", {
    environment           = var.environment
    region                = var.region
    owner                 = var.owner
    garfana_api_TFC_token = data.hcp_vault_secrets_secret.garfana_api_TFC_token.secret_value
  })
}


# Get AMI ID
data "aws_ami" "amazon_linux_2" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["amzn2-ami-kernel-5.10-hvm-*-x86_64-gp2"]
  }
}

# Create a Security Group to allow SSH and HTTP traffic
resource "aws_security_group" "tfbi_infra_sg" {
  name = "tfbi_infra_sg-${var.environment}-${var.server}"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Allow SSH from anywhere (for demonstration purposes, restrict this in production)
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Allow HTTP from anywhere (for demonstration purposes, restrict this in production)
  }

  ingress {
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Allow Garfana access from anywhere (for demonstration purposes, restrict this in production)
  }

  ingress {
    from_port   = 9090
    to_port     = 9090
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Allow Prometheus access from anywhere (for demonstration purposes, restrict this in production)
  }

  ingress {
    from_port   = 9100
    to_port     = 9100
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Allow Node Exporter access from anywhere (for demonstration purposes, restrict this in production)
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"] # Allow all outbound traffic
  }

  tags = {
    Name        = "tfbi_infra_sg-${var.environment}-${var.server}"
    owner       = var.owner
    environment = var.environment
  }
}
