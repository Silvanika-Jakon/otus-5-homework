#!/bin/bash
nfss_ip=10.99.217.7

apt install nfs-common -y
echo "$nfss_ip:/srv/share/ /mnt nfs vers=3,noauto,x-systemd.automount 0 0"
systemctl daemon-reload
systemctl restart remote-fs.target 

touch /mnt/client_file