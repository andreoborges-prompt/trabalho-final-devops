#!/usr/bin/env bash
echo "configuracao de chaves"
sudo tee -a /home/vagrant/.ssh/authorized_keys > /dev/null <<EOT
ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQC1YhgC2nwZaMV0+xlurGl61+5v8/L5paJYQQN0iinBe5+WMnNobpah2pJNF1edLiCdIGBa88J8PfC/LAOFT1SE+nLyAKSY10tRfJ6JkEMan/bM9j+SGr1nqBR4HUuQb+jQUDslu0D6MR8f2Z/V9fi442MQmuQ6Gtw1Qe9SFd5awRlf+lKQCzaHjQPLIAivMk4depRN/vPdKgfiMBxRBXQAYuuO4zrwjrqEzMUBfcl3n3rSoFJnDPJ1/IsMy8fxvTast6jt7Vezjg6USRLwoYsq0wRazkgNnIxIYl+L+YNMeHifuLSVNWh75xI5myZ891UKHQoxKaJBtLKFB3WZgZgoABLL11sGi2Ne5Ed/u1+5/ZCDOnYsgozOGfRM/ELumbfJoz7Zx9FybSeF3VEttJNYfT8Yi4gA8u+miAgkz84Ink3nFckiQEYFBDSGsM1/BmLL9zUi1Wr1PflAvTo8CrlyT1QFTq/mih2NP8o/s4jmirOW+KDEwO/K30Qp+SMtBRM= vagrant@control-node
EOT

systemctl enable firewalld
systemctl start firewalld
firewall-cmd --permanent --add-service=http
firewall-cmd --reload