#!/bin/bash
# Red team (Breaker) - CIS Controls v8 check for Linux server
# Only reads settings, does not change anything.
# Run:  sudo bash check-linux.sh
#
# CIS 4.4 - Firewall on servers

if [ "$EUID" -ne 0 ]; then
    echo "Please run with sudo: sudo bash $0"
    exit 1
fi

echo "Computer: $(hostname)"
echo "OS: $(grep PRETTY_NAME /etc/os-release | cut -d= -f2 | tr -d '\"')"
echo ""

ok=0
reason=""

# 1) ufw (Ubuntu default)
if command -v ufw >/dev/null 2>&1 && ufw status | grep -q "Status: active"; then
    if ufw status verbose | grep -q "deny (incoming)\|reject (incoming)"; then
        ok=1; reason="ufw is active, incoming is denied by default"
    else
        reason="ufw is active, but incoming is allowed by default"
    fi

# 2) firewalld (RHEL, Fedora, Rocky...)
elif command -v firewall-cmd >/dev/null 2>&1 && systemctl is-active --quiet firewalld; then
    ok=1; reason="firewalld is running"

# 3) nftables / iptables rules made by hand
elif command -v nft >/dev/null 2>&1 && nft list ruleset 2>/dev/null | grep -q "hook input.*policy drop"; then
    ok=1; reason="nftables input policy is drop"
elif command -v iptables >/dev/null 2>&1 && iptables -S INPUT 2>/dev/null | grep -q "^-P INPUT DROP"; then
    ok=1; reason="iptables INPUT policy is DROP"

else
    reason="No active firewall found (ufw, firewalld, nftables, iptables)"
fi

if [ "$ok" -eq 1 ]; then
    echo -e "\e[32m[PASS]\e[0m CIS 4.4 - Firewall on server"
else
    echo -e "\e[31m[FAIL]\e[0m CIS 4.4 - Firewall on server"
fi
echo "       $reason"
