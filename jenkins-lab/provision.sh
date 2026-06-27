#!/usr/bin/env bash
set -e

echo "=========================================="
echo " Instalando Jenkins + Docker no Rocky 9"
echo "=========================================="

echo "Atualizando pacotes..."
dnf update -y

echo "Instalando dependências básicas..."
dnf install -y \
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
dnf install -y java-21-openjdk java-21-openjdk-devel

echo "Verificando versão do Java..."
java -version

echo "=========================================="
echo " Configurando firewall antes dos serviços"
echo "=========================================="

systemctl enable --now firewalld

firewall-cmd --permanent --add-port=8080/tcp
firewall-cmd --reload

echo "=========================================="
echo " Configurando repositório do Jenkins"
echo "=========================================="

# FIX: importar chave GPG antes de instalar, senão o dnf rejeita o pacote
rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io-2023.key

wget -O /etc/yum.repos.d/jenkins.repo \
  https://pkg.jenkins.io/rpm-stable/jenkins.repo

echo "Instalando Jenkins..."
dnf install -y jenkins

echo "Recarregando systemd..."
systemctl daemon-reload

echo "Habilitando e iniciando Jenkins..."
systemctl enable --now jenkins

echo "=========================================="
echo " Instalando Docker"
echo "=========================================="

echo "Adicionando repositório oficial do Docker..."
dnf config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo

echo "Instalando Docker e plugins..."
dnf install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

echo "Habilitando e iniciando Docker..."
systemctl enable --now docker

echo "Adicionando usuários ao grupo docker..."
usermod -aG docker vagrant
usermod -aG docker jenkins

echo "=========================================="
echo " Validações"
echo "=========================================="

echo "Versão do Docker:"
docker --version

echo "Versão do Docker Compose:"
docker compose version

echo "Status do Jenkins:"
systemctl status jenkins --no-pager || true

echo "Senha inicial do Jenkins:"
# Aguarda o Jenkins terminar de inicializar antes de ler a senha
timeout 60 bash -c 'until [ -f /var/lib/jenkins/secrets/initialAdminPassword ]; do sleep 2; done'
cat /var/lib/jenkins/secrets/initialAdminPassword || echo "Arquivo de senha ainda não gerado — aguarde o Jenkins inicializar completamente."

echo "=========================================="
echo " Instalação concluída!"
echo " Acesse: http://localhost:8080"
echo "AVISO: para usar Docker como usuário vagrant,"
echo "       reconecte a sessão SSH (vagrant ssh)."
echo "=========================================="