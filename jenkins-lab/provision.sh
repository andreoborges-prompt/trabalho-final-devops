#!/usr/bin/env bash
set -e

echo "=========================================="
echo " Instalando Jenkins + Docker no Rocky 9"
echo "=========================================="

echo "Atualizando pacotes..."
sudo dnf update -y

echo "Instalando dependências básicas..."
sudo dnf install -y \
  dnf-utils \
  dnf-plugins-core \
  yum-utils \
  firewalld \
  wget \
  unzip \
  fontconfig \
  tar \
  net-tools \
  epel-release

echo "Instalando Java 21..."
sudo dnf install -y java-21-openjdk java-21-openjdk-devel

echo "Verificando versão do Java..."
java -version

echo "=========================================="
echo " Configurando repositório do Jenkins"
echo "=========================================="

sudo wget -O /etc/yum.repos.d/jenkins.repo \
  https://pkg.jenkins.io/rpm-stable/jenkins.repo

echo "Instalando Jenkins..."
sudo dnf install -y jenkins

echo "Recarregando systemd..."
sudo systemctl daemon-reload

echo "Habilitando e iniciando Jenkins..."
sudo systemctl enable --now jenkins

echo "=========================================="
echo " Instalando Docker"
echo "=========================================="

echo "Adicionando repositório oficial do Docker..."
sudo dnf config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo

echo "Instalando Docker e plugins..."
sudo dnf install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

echo "Habilitando e iniciando Docker..."
sudo systemctl enable --now docker

echo "Adicionando usuários ao grupo docker..."
sudo usermod -aG docker vagrant
sudo usermod -aG docker jenkins

echo "=========================================="
echo " Configurando firewall"
echo "=========================================="

echo "Habilitando firewall..."
sudo systemctl enable --now firewalld

echo "Liberando portas necessárias..."
sudo firewall-cmd --permanent --add-service=http
sudo firewall-cmd --permanent --add-port=8080/tcp

echo "Recarregando firewall..."
sudo firewall-cmd --reload

echo "=========================================="
echo " Validações"
echo "=========================================="

echo "Versão do Docker:"
docker --version

echo "Versão do Docker Compose:"
docker compose version

echo "Status do Jenkins:"
sudo systemctl status jenkins --no-pager || true

echo "Senha inicial do Jenkins:"
sudo cat /var/lib/jenkins/secrets/initialAdminPassword || true

echo "=========================================="
echo " Instalação concluída!"
echo " Acesse: http://localhost:8080"
echo "=========================================="