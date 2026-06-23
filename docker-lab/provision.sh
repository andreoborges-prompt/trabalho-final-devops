#!/usr/bin/env bash
echo "atualizacao de pacotes"
sudo dnf update -y

echo "instalcao de dependencias"
sudo dnf install -y dnf-utils dnf-plugins-core yum-utils 

echo "adiconando repositorio do docker"
sudo dnf config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo

echo "instalar plugins do docker"
sudo dnf install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

echo "Habilitar o docker"
sudo systemctl enable --now docker

echo "adicionar o usuario vagrant ao grupo docker"
sudo usermod -aG docker vagrant

echo "habilitar firewalld"
sudo systemctl enable --now firewalld

echo "liberar portas e serviço http"
sudo firewall-cmd --permanent --add-service=http
sudo firewall-cmd --permanent --add-port=8080/tcp
sudo firewall-cmd --reload

echo "instalacao concluida"
docker --version
docker compose version 

