#!/bin/sh
set -e
mkdir -p /run/sshd
/usr/sbin/sshd
exec named -g -u bind