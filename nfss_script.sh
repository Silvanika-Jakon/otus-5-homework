#!/bin/bash
nfsc_ip=10.99.217.6

apt update
apt install nfs-kernel-server -y

mkdir -p /srv/share/upload
chown -R nobody:nogroup /srv/share
chmod 0777 /srv/share/upload

cat << EOF > /etc/exports
/srv/share $nfsc_ip/32(rw,sync,root_squash)
EOF

exportfs -r
touch /srv/share/upload/check_file