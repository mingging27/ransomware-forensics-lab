#!/bin/sh
# INT: 개인정보가 없는 무작위 더미 데이터 20개 (약 1.4MB)
sudo mkdir -p /srv/data && sudo chown "$USER": /srv/data
for i in $(seq 1 20); do head -c 50000 /dev/urandom | base64 > /srv/data/file$i.txt; done
ls /srv/data | wc -l ; du -sh /srv/data
