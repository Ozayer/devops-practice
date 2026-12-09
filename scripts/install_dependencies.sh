#!/bin/bash
set -e
sudo dnf install -y tomcat9
sudo dnf install -y httpd
sudo tee /etc/httpd/conf.d/tomcat_manager.conf > /dev/null << 'EOF'
<VirtualHost *:80>
  ServerAdmin root@localhost
  ServerName app.nextwork.com
  DefaultType text/html
  ProxyRequests off
  ProxyPreserveHost On
  ProxyPass / http://localhost:8080/nextwork-web-project/
  ProxyPassReverse / http://localhost:8080/nextwork-web-project/
</VirtualHost>
EOF