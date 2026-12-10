terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# Получаем информацию о стандартной VPC
data "aws_vpc" "default" {
  default = true
}

# Находим актуальный образ Amazon Linux
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

# Создаём Security Group
resource "aws_security_group" "web_sg" {
  name        = "student-web-sg"
  description = "Allow HTTP access"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "HTTP access"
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
}

# Создаём EC2
resource "aws_instance" "web_server" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.web_sg.id]

  user_data = <<-EOF
    #!/bin/bash
    dnf install -y httpd
    systemctl enable --now httpd
    cat > /var/www/html/index.html <<'HTML'
    <!DOCTYPE html>
    <html lang="ru">
    <head>
      <meta charset="UTF-8">
      <title>AWS Terraform Lab — Лицей</title>
      <style>
        body { font-family: Arial, sans-serif; background: #f4f6f8;
               color: #333; margin: 0; padding: 0; }
        header { background: #1e3a5f; color: #fff; padding: 20px;
                 text-align: center; }
        main { max-width: 800px; margin: 20px auto; padding: 0 20px; }
        section { background: #fff; padding: 20px; margin-bottom: 20px;
                  border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
        footer { background: #1e3a5f; color: #fff; text-align: center;
                 padding: 15px; }
      </style>
    </head>
    <body>
      <header>
        <h1>Мой первый сайт через Terraform!</h1>
        <p>Сервер создан автоматически в AWS.</p>
      </header>
      <main>
        <section>
          <h2>О проекте</h2>
          <p>Тема: Infrastructure as Code</p>
          <p>Лицей: <strong>Название лицея</strong></p>
          <p>Студент: <strong>Фамилия Имя</strong></p>
          <p>Группа: <strong>__________</strong></p>
        </section>
        <section>
          <h2>Что было сделано</h2>
          <ul>
            <li>Описан EC2-сервер в файле main.tf</li>
            <li>Создана Security Group для HTTP</li>
            <li>Через user_data автоматически установлен Apache и размещён сайт</li>
            <li>Инфраструктура развёрнута командой terraform apply</li>
          </ul>
        </section>
      </main>
      <footer>
        <p>© 2025 Учебный проект AWS + Terraform</p>
      </footer>
    </body>
    </html>
    HTML
  EOF

  tags = {
    Name    = "student-terraform-web"
    Project = "AWS-College-Lab"
  }
}