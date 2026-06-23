#!/usr/bin/env bash
echo "atualizacao de pacotes"
sudo dnf update -y

echo "instalacao de dependencias"
sudo dnf install -y dnf-utils dnf-plugins-core yum-utils firewalld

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

echo "liberando portas para o Docker Swarm"

#Porta de gerenciamento do cluster Swarm
sudo firewall-cmd --permanent --add-port=2377/tcp

#Comunicacao entre os nodes swarm
sudo firewall-cmd --permanent --add-port=7946/tcp
#Descoberta de nodes
sudo firewall-cmd --permanent --add-port=7946/udp

#Rede overlay(bridge) do Docker Swarm
sudo firewall-cmd --permanent --add-port=4789/udp

#Habilitar portas de servico
sudo firewall-cmd --permanent --add-service=http
sudo firewall-cmd --permanent --add-port=80/tcp

#habilitando servicos extras 
sudo firewall-cmd --permanent --add-port=8080/tcp
sudo firewall-cmd --permanent --add-port=8090/tcp

echo "recarregando o firewall"
sudo firewall-cmd reload

echo "instalacao concluida! :D"

echo "versao do docker:"
docker --version

echo "versao do docker compose"
docker compose version





