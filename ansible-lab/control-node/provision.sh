#!/usr/bin/env bash
echo "Instalando e configurando dependências..." 
sudo dnf install -y epel-release
echo "Instalando e configurando o Ansible..."
sudo dnf install -y ansible
echo "Configutando o /etc/hosts..."
sudo tee -a /etc/hosts > /dev/null <<EOT
192.168.1.2 control-node
192.168.1.3 app01
192.168.1.4 db01
EOT