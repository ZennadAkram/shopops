data "aws_iam_instance_profile" "jenkins" {
  name = "LabInstanceProfile"
}

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_security_group" "jenkins" {
  name        = "shopops-jenkins-sg"
  description = "Restricted access to ShopOps Jenkins"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "Jenkins web interface - my IP only"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["105.109.37.78/32"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "shopops-jenkins-sg"
    Project = var.project_name
  }
}

resource "aws_instance" "jenkins" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = "t3.small"
  subnet_id                   = aws_subnet.public[0].id
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.jenkins.id]
  iam_instance_profile        = data.aws_iam_instance_profile.jenkins.name

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
  }

  user_data = <<-USERDATA
    #!/bin/bash
    set -euxo pipefail

    dnf update -y
    dnf install -y java-21-amazon-corretto git docker awscli-2 wget tar

    systemctl enable --now docker
    usermod -aG docker ec2-user

    cat > /etc/yum.repos.d/jenkins.repo <<'REPO'
    [jenkins]
    name=Jenkins
    baseurl=https://pkg.jenkins.io/redhat-stable
    gpgcheck=0
    enabled=1
    REPO

    dnf install -y jenkins
    systemctl enable --now jenkins
    usermod -aG docker jenkins

    curl -fsSL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/install.sh | sh -s -- -b /usr/local/bin

    curl -fsSLo /usr/local/bin/kubectl \
      https://dl.k8s.io/release/$(curl -fsSL https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl
    chmod +x /usr/local/bin/kubectl
  USERDATA

  tags = {
    Name    = "shopops-jenkins"
    Project = var.project_name
  }
}
