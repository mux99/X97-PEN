# Student attack box - starts on the DMZ network only (external
# attacker foothold). Base Kali image; add tools as the course needs
# them session by session rather than installing everything up front.

FROM kalilinux/kali-rolling

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        nmap dnsutils whois iputils-ping curl \
        smbclient enum4linux-ng hydra john \
        openssh-client netcat-traditional \
        subfinder nano man recon-ng\
    && rm -rf /var/lib/apt/lists/*

COPY recon-ng.demo /recon-ng.demo

WORKDIR /root
CMD ["sleep", "infinity"]
