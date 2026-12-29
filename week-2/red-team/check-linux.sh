#!/bin/bash
# Red team (Breaker) - CIS Controls v8 check for Linux server
# Only reads settings, does not change anything.
# Run:  sudo bash check-linux.sh
#
# CIS 4.4 - Firewall on servers
#
# Week 2 Session B: the result is also saved as a risk register (CSV)
# next to the script: risk-register-<hostname>.csv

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

# ---------- risk register (CSV) ----------
csv="$(cd "$(dirname "$0")" && pwd)/risk-register-$(hostname).csv"
if [ "$ok" -eq 1 ]; then failed="FALSE"; else failed="TRUE"; fi

# put every field in quotes, so commas inside the text don't break the CSV
q() { printf '"%s"' "${1//\"/\"\"}"; }

{
    echo '"Risk description","Control type (CIS)","Has the test failed","Risk Resolvement Direction","Mitigation","Evidence of the output"'
    echo "$(q "Server can be reached on any open port from the network"),$(q "CIS 4.4 - Firewall on server"),$(q "$failed"),$(q "Reduce"),$(q "sudo ufw allow OpenSSH; sudo ufw default deny incoming; sudo ufw enable"),$(q "$(hostname) | $reason")"
} > "$csv"

# the script runs with sudo, so give the file back to the normal user
[ -n "$SUDO_USER" ] && chown "$SUDO_USER" "$csv"
echo ""
echo "Risk register saved to: $csv"
