#!/bin/sh
# DMZ: 웹 서버와 웹셸 '표식' 파일 (명령을 실행하지 않는 텍스트 파일)
sudo systemctl enable --now nginx
sudo mkdir -p /var/www/html/uploads
echo "LAB DUMMY MARKER - no function" | sudo tee /var/www/html/uploads/cmd.jsp
