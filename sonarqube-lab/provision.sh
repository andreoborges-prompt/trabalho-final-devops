#!/usr/bin/env bash
set -e

dnf update -y

dnf install -y wget unzip java-21-openjdk java-21-openjdk-devel fontconfig tar net-tools firewalld

java --version

if ! id "sonar" &>/dev/null; then
    useradd --system --no-create-home --shell /bin/false sonar
fi

cat > /etc/sysctl.d/99-sonarqube.conf <<EOF
vm.max_map_count=524288
EOF

sysctl --system

cat > /etc/security/limits.d/99-sonarqube.conf <<EOF
sonar - nofile 131072
sonar - nproc 8192
EOF

cd /tmp

wget -O sonarqube.zip https://binaries.sonarsource.com/Distribution/sonarqube/sonarqube-26.5.0.122743.zip

systemctl stop sonar 2>/dev/null || true

rm -rf /opt/sonarqube
rm -rf /opt/sonarqube-*

unzip -q sonarqube.zip -d /opt/

mv /opt/sonarqube-26.5.0.122743 /opt/sonarqube

chown -R sonar:sonar /opt/sonarqube

cat >> /opt/sonarqube/conf/sonar.properties <<EOF
sonar.web.host=0.0.0.0
sonar.web.port=9000
EOF

cat > /etc/systemd/system/sonar.service <<EOF
[Unit]
Description=SonarQube Service
After=network.target
[Service]
Type=forking
User=sonar
Group=sonar
ExecStart=/opt/sonarqube/bin/linux-x86-64/sonar.sh start
ExecStop=/opt/sonarqube/bin/linux-x86-64/sonar.sh stop
Restart=always
RestartSec=10
LimitNOFILE=131072
LimitNPROC=8192
TimeoutStartSec=300
TimeoutStopSec=120
[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable --now sonar

systemctl enable --now firewalld
firewall-cmd --permanent --add-service=http
firewall-cmd --permanent --add-port=9000/tcp
firewall-cmd --reload

cd /tmp

wget -O sonar-scanner.zip https://binaries.sonarsource.com/Distribution/sonar-scanner-cli/sonar-scanner-cli-8.0.1.6346-linux-x64.zip

rm -rf /opt/sonar-scanner
rm -rf /opt/sonar-scanner-*
rm -f /usr/local/bin/sonar-scanner

unzip -q sonar-scanner.zip -d /opt/

mv /opt/sonar-scanner-8.0.1.6346-linux-x64 /opt/sonar-scanner

chown -R sonar:sonar /opt/sonar-scanner

cat > /etc/profile.d/sonar-scanner.sh <<EOF
export PATH=\$PATH:/opt/sonar-scanner/bin
EOF

chmod +x /etc/profile.d/sonar-scanner.sh

ln -sf /opt/sonar-scanner/bin/sonar-scanner /usr/local/bin/sonar-scanner

/opt/sonar-scanner/bin/sonar-scanner --version

export PATH=$PATH:/opt/sonar-scanner/bin





