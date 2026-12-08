 FROM nginx:1.25-alpine

 #for conveniance, this is not realistic at all
RUN apk add --no-cache \
        nmap nmap-scripts nmap-ncat \
        bind-tools whois iputils curl \
        samba-client hydra john \
        openssh-client netcat-openbsd \
        nano net-tools iproute2
 
COPY ssh/sshd-mgmt.conf /tmp/sshd-mgmt.conf
COPY ssh/banner.txt /etc/ssh/banner.txt

RUN apk add --no-cache openssh sudo && \
    ssh-keygen -A && \
    adduser -D -s /bin/sh itadmin && \
    echo 'itadmin:Norvantec1979!' | chpasswd && \
    echo 'root:Norvantec1979!' | chpasswd && \
    addgroup itadmin wheel && \
    echo '%wheel ALL=(ALL) ALL' > /etc/sudoers.d/wheel && \
    cat /tmp/sshd-mgmt.conf >> /etc/ssh/sshd_config && \
    rm /tmp/sshd-mgmt.conf && \
    printf '#!/bin/sh\n/usr/sbin/sshd\n' > /docker-entrypoint.d/05-sshd.sh && \
    chmod +x /docker-entrypoint.d/05-sshd.sh

 COPY html/ /usr/share/nginx/html/
 COPY default.conf /etc/nginx/conf.d/default.conf
 
EXPOSE 80 22