resource "aws_security_group" "ssh" {
  name        = "ubuntu-sg"
  description = "Autorise SSH"

  ingress {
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
}

# L'interface secondaire dans le subnet privé
resource "aws_network_interface" "private" {
  subnet_id       = var.private_subnet_id
  security_groups = [aws_security_group.private.id]
  # private_ips   = ["10.0.2.15"]  # optionnel, sinon IP auto
  tags = {
    Name = "kube-summer-camp-eni-private"
  }
}

resource "aws_network_interface_attachment" "private" {
  instance_id          = aws_instance.ubuntu.id
  network_interface_id = aws_network_interface.private.id
  device_index         = 1
}

resource "aws_instance" "ubuntu" {
  ami                    = var.ubuntu_image
  instance_type          = var.ubuntu_instance_type
  availability_zone      = var.az1
  key_name               = var.ubuntu_keyname
  vpc_security_group_ids = [aws_security_group.ssh.id]

  tags = {
    Name = "kube-summer-camp"
  }
}

