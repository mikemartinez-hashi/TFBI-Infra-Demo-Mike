#!/bin/bash
export environment="${environment}"
export region="${region}"
export owner="${owner}"
export garfana_api_TFC_token="${garfana_api_TFC_token}"
export TF_API_TOKEN="${garfana_api_TFC_token}"
export TF_ORGANIZATIONS="Mikes_sandbox"
export TFE_ADDRESS="https://app.terraform.io"  # For TFE, substitute with TFE address instead

# Update system
sudo yum update -y
sudo amazon-linux-extras install -y epel

# Install common tools
sudo yum install -y git wget unzip

# Install Docker and Docker Compose
sudo yum install -y docker
sudo systemctl start docker
sudo systemctl enable docker
sudo usermod -aG docker ec2-user

# Install Docker Compose (v2)
sudo curl -L https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m) -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# Install Terraform and HCP CLI
sudo yum install -y yum-utils
sudo yum-config-manager --add-repo https://rpm.releases.hashicorp.com/AmazonLinux/hashicorp.repo
sudo yum -y install terraform
sudo yum -y install hcp

# Clone the TFBI-Demo repo into ec2-user's home
sudo -u ec2-user git clone https://github.com/mikemartinez-hashi/TFBI-Demo.git /home/ec2-user/TFBI-Demo

# Confirm installations
terraform -version
hcp version
docker --version
docker-compose version
git --version

# Run docker-compose up -d in the cloned repo directory as ec2-user
cd /home/ec2-user/TFBI-Demo && docker-compose up -d






