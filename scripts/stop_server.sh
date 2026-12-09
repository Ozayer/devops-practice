#!/bin/bash
sudo systemctl stop httpd.service || true
sudo systemctl stop tomcat9.service || true