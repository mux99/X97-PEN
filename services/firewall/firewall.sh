#!/bin/sh
set -e
EXT=10.60.50.0/24      # new external network
DMZ=10.60.10.0/24
CORP=10.60.20.0/24
PROD=10.60.30.0/24
MGMT=10.60.40.0/24
WEB=10.60.10.10       # web01
VPN=10.60.10.12       # vpn-gw
FTP=10.60.10.13       # ftp01
DNS=10.60.10.53       # dns01
RTR_EXT=10.60.50.254

iptables -F FORWARD
iptables -t nat -F PREROUTING
iptables -t nat -F POSTROUTING
iptables -P FORWARD DROP
iptables -A FORWARD -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A FORWARD -m conntrack --ctstate INVALID -j DROP

# Internet -> DMZ: published services only (port forwarding on the router)
iptables -t nat -A PREROUTING -s $EXT -d $RTR_EXT -p tcp --dport 80   -j DNAT --to-destination $WEB:80
iptables -t nat -A PREROUTING -s $EXT -d $RTR_EXT -p udp --dport 1194 -j DNAT --to-destination $VPN:1194
iptables -t nat -A PREROUTING -s $EXT -d $RTR_EXT -p tcp --dport 22   -j DNAT --to-destination $WEB:22
iptables -A FORWARD -s $EXT -m conntrack --ctstate DNAT -j ACCEPT

# Internet -> DMZ: hosts reachable directly (routed, no NAT)
iptables -A FORWARD -s $EXT -d $DNS -p udp --dport 53 -j ACCEPT
iptables -A FORWARD -s $EXT -d $DNS -p tcp --dport 53 -j ACCEPT    # TCP: zone transfer
iptables -A FORWARD -s $EXT -d $FTP -p tcp -m multiport --dports 21,21100:21110 -j ACCEPT

iptables -A FORWARD -s $EXT -j DROP

iptables -t nat -A POSTROUTING -d $EXT ! -s $EXT -j SNAT --to-source $RTR_EXT
iptables -t nat -A POSTROUTING -s $EXT -d $DMZ -j MASQUERADE

# Inside -> out
iptables -A FORWARD -s $CORP -d $DMZ -j ACCEPT
iptables -A FORWARD -s $CORP -d $EXT -j ACCEPT
iptables -A FORWARD -s $MGMT -j ACCEPT                       # admins reach everything
iptables -A FORWARD -s $CORP -d $PROD -p tcp -m multiport --dports 22,3306 -j ACCEPT   # adjust to ERP/QC ports

# DMZ -> inside: nothing by default
# (add one deliberate hole here as a planted finding, e.g. DMZ -> fs01 SMB)

iptables -A FORWARD -m limit --limit 10/min -j LOG --log-prefix "FW-DROP "