# Домашнее задание: NFS  
## Задание  
Запустить 2 виртуальных машины (сервер NFS и клиента);  
Hа сервере NFS должна быть подготовлена и экспортирована директория;  
В экспортированной директории должна быть поддиректория с именем upload с правами на запись в неё;  
экспортированная директория должна автоматически монтироваться на клиенте при старте виртуальной машины (systemd, autofs или fstab — любым способом);  
Mонтирование и работа NFS на клиенте должна быть организована с использованием NFSv3.  


## Выполнение:  
Шаги на сервере NFS:  
```
apt install nfs-kernel-server -y #устанавливаем необходимые пакеты
...
ss -ntlpu #проверяем, что порты необходимых служб прослушивают подключения
Netid    State      Recv-Q     Send-Q         Local Address:Port          Peer Address:Port    Process
udp      UNCONN     0          0                    0.0.0.0:46266              0.0.0.0:*
udp      UNCONN     0          0                    0.0.0.0:42275              0.0.0.0:*        users:(("rpc.mountd",pid=2191,fd=9))
udp      UNCONN     0          0                    0.0.0.0:54990              0.0.0.0:*        users:(("rpc.mountd",pid=2191,fd=4))
udp      UNCONN     0          0                    0.0.0.0:42762              0.0.0.0:*        users:(("rpc.statd",pid=2175,fd=8))
udp      UNCONN     0          0                 127.0.0.54:53                 0.0.0.0:*        users:(("systemd-resolve",pid=534,fd=16))
udp      UNCONN     0          0              127.0.0.53%lo:53                 0.0.0.0:*        users:(("systemd-resolve",pid=534,fd=14))
udp      UNCONN     0          0                    0.0.0.0:111                0.0.0.0:*        users:(("rpcbind",pid=1638,fd=5),("systemd",pid=1,fd=226))
udp      UNCONN     0          0                    0.0.0.0:60000              0.0.0.0:*        users:(("rpc.mountd",pid=2191,fd=7))
udp      UNCONN     0          0                  127.0.0.1:656                0.0.0.0:*        users:(("rpc.statd",pid=2175,fd=7))
tcp      LISTEN     0          4096           127.0.0.53%lo:53                 0.0.0.0:*        users:(("systemd-resolve",pid=534,fd=15))
tcp      LISTEN     0          4096                 0.0.0.0:22                 0.0.0.0:*        users:(("sshd",pid=857,fd=3),("systemd",pid=1,fd=89))
tcp      LISTEN     0          64                   0.0.0.0:2049               0.0.0.0:*
tcp      LISTEN     0          4096                 0.0.0.0:111                0.0.0.0:*        users:(("rpcbind",pid=1638,fd=4),("systemd",pid=1,fd=225))
tcp      LISTEN     0          4096                 0.0.0.0:39041              0.0.0.0:*        users:(("rpc.statd",pid=2175,fd=9))
tcp      LISTEN     0          4096              127.0.0.54:53                 0.0.0.0:*        users:(("systemd-resolve",pid=534,fd=17))
tcp      LISTEN     0          128                127.0.0.1:6010               0.0.0.0:*        users:(("sshd",pid=995,fd=7))
tcp      LISTEN     0          4096                 0.0.0.0:44713              0.0.0.0:*        users:(("rpc.mountd",pid=2191,fd=10))
tcp      LISTEN     0          64                   0.0.0.0:40317              0.0.0.0:*
tcp      LISTEN     0          4096                 0.0.0.0:50207              0.0.0.0:*        users:(("rpc.mountd",pid=2191,fd=5))
tcp      LISTEN     0          4096                 0.0.0.0:40087              0.0.0.0:*        users:(("rpc.mountd",pid=2191,fd=8))
mkdir -p /srv/share/upload #создаем директорию

chown -R nobody:nogroup /srv/share #даем директории необходимого овнера и группу

chmod 0777 /srv/share/upload #даем директории необходимые права 

cat << EOF > /etc/exports
/srv/share 10.99.217.6/32(rw,sync,root_squash)
EOF

exportfs -r
exportfs: /etc/exports [1]: Neither 'subtree_check' or 'no_subtree_check' specified for export "10.99.217.6/32:/srv/share".
  Assuming default behaviour ('no_subtree_check').
  NOTE: this default has changed since nfs-utils version 1.0.x

exportfs -s
/srv/share  10.99.217.6/32(sync,wdelay,hide,no_subtree_check,sec=sys,rw,secure,root_squash,no_all_squash)

cd /srv/share/upload/

touch check_file
```

На клиенте:  
```
apt install nfs-common -y #устанавливаем необходимые пакеты

echo "10.99.217.7:/srv/share/ /mnt nfs vers=3,noauto,x-systemd.automount 0 0" >> /etc/fstab #добавляем монтирование NFS диска в fstab

systemctl daemon-reload #перезагружаем настройки демона
systemctl restart remote-fs.target #перезагружаем remote-fs.target
mount | grep mnt #точки монтирования до перехода в директорию
systemd-1 on /mnt type autofs (rw,relatime,fd=73,pgrp=1,timeout=0,minproto=5,maxproto=5,direct,pipe_ino=144097)
cd /mnt

mount | grep mnt #точки монтирования после перехода в директорию
systemd-1 on /mnt type autofs (rw,relatime,fd=73,pgrp=1,timeout=0,minproto=5,maxproto=5,direct,pipe_ino=144097)
10.99.217.7:/srv/share/ on /mnt type nfs (rw,relatime,vers=3,rsize=524288,wsize=524288,namlen=255,hard,proto=tcp,timeo=600,retrans=2,sec=sys,mount

touch client_file #создание тестового файла
```

Все дальнейшие проверки показали, что настройка произведена правильно.  

### Дополнительное задание  
настроить аутентификацию через KERBEROS с использованием NFSv4  

### Выполнение задания  
На сервере kerberos:  
```
apt install -y krb5-kdc krb5-admin-server #устанавливаем необходимые пакеты для иницалиазции домена

nano /etc/krb5.conf #изменяем конфиг
[libdefaults]
 default_realm = RVLAB.LOCAL
 dns_lookup_realm = false
 dns_lookup_kdc = false
 ticket_lifetime = 24h
 forwardable = true

[realms]
 RVLAB.LOCAL = {
  kdc = efilimonova-kerberos.rvlab.local
  admin_server = efilimonova-kerberos.rvlab.local
 }

[domain_realm]
 .rvlab.local = RVLAB.LOCAL
 rvlab.local = RVLAB.LOCAL

kdb5_util create -s -r RVLAB.LOCAL #инициализируем домен

kadmin.local #создаем принципал для пользователя и для nfs сервера
Authenticating as principal root/admin@RVLAB.LOCAL with password.
kadmin.local:  addprinc user1
No policy specified for user1@RVLAB.LOCAL; defaulting to no policy
Enter password for principal "user1@RVLAB.LOCAL":
Re-enter password for principal "user1@RVLAB.LOCAL":
Principal "user1@RVLAB.LOCAL" created.
kadmin.local:  addprinc -randkey nfs/efilimonova-nfssrv.rvlab.local
No policy specified for nfs/efilimonova-nfssrv.rvlab.local@RVLAB.LOCAL; defaulting to no policy
Principal "nfs/efilimonova-nfssrv.rvlab.local@RVLAB.LOCAL" created.
kadmin.local:  ktadd nfs/efilimonova-nfssrv.rvlab.local
Entry for principal nfs/efilimonova-nfssrv.rvlab.local with kvno 2, encryption type aes256-cts-hmac-sha1-96 added to keytab FILE:/etc/krb5.keytab.
Entry for principal nfs/efilimonova-nfssrv.rvlab.local with kvno 2, encryption type aes128-cts-hmac-sha1-96 added to keytab FILE:/etc/krb5.keytab.
kadmin.local:  q
```
На сервере NFS:  
```
apt install krb5-user #устаналиваем пакет для входа в домен

scp root@10.99.217.8:/etc/krb5.keytab /etc/krb5.keytab #копируем конфиги для обращения к нужному серверу
scp root@10.99.217.8:/etc/krb5.conf /etc/krb5.conf 

mkdir /srv/k5-test

echo "/srv/k5-test *(rw,sec=krb5p,fsid=0,no_subtree_check)" >> /ect/exports #добавляем директорию для публикации с авторизацией через krb5p

exportfs -fr #обновляем ресурсы публикации

exportfs -s
/srv/share  10.99.217.6/32(sync,wdelay,hide,no_subtree_check,sec=sys,rw,secure,root_squash,no_all_squash)
/srv/k5-test  *(sync,wdelay,hide,no_subtree_check,fsid=0,sec=krb5p,rw,secure,root_squash,no_all_squash)

useradd -u 10001 user1 #добавляем пользователя и даем ему права на папку
chown user1:user1 /srv/k5-test
```

На клиенте:  
```
apt install krb5-user #устаналиваем пакет для входа в домен

scp root@10.99.217.8:/etc/krb5.keytab /etc/krb5.keytab #копируем конфиги для обращения к нужному серверу
scp root@10.99.217.8:/etc/krb5.conf /etc/krb5.conf

useradd -u 10001 user1 #добавляем пользователя

mount -o sec=krb5p efilimonova-nfssrv.rvlab.local:/ /mnt/nfs #монтируем сетевую папку

su - user
/bin/bash
kinit user1 #авторизуемся под созданным пользователем

ls -al /mnt/nfs #проверяем доступ до папки
total 12
drwxr-xr-x 2 user1  user1   4096 Feb  8 22:48 .
drwxr-xr-x 4 nobody nogroup 4096 Feb  8 21:59 ..
-rw-rw-r-- 1 user1  user1      8 Feb  8 22:48 test
-rw-r--r-- 1 user1  user1      0 Feb  8 21:35 test_file

mount | grep efilimonova
efilimonova-nfssrv.rvlab.local:/srv/k5-test on /mnt/nfs type nfs (rw,relatime,vers=3,rsize=524288,wsize=524288,namlen=255,hard,proto=tcp,timeo=600,retrans=2,sec=krb5p,mountaddr=10.99.217.7,mountvers=3,mountport=59459,mountproto=udp,local_lock=none,addr=10.99.217.7)
```
