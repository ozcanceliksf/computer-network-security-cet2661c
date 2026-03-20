#!/bin/bash
# ============================================================
# firewall_rules.sh — Basic iptables Firewall Configuration
# Author: Ozcan Celik | Computer & Network Security CET2661C
# ============================================================

echo "============================================"
echo " FIREWALL CONFIGURATION — iptables"
echo " $(date)"
echo "============================================"

# Flush existing rules
echo "[*] Flushing existing rules..."
iptables -F
iptables -X
iptables -Z

# Default policies — drop everything
echo "[*] Setting default DROP policies..."
iptables -P INPUT DROP
iptables -P FORWARD DROP
iptables -P OUTPUT ACCEPT

# Allow loopback
echo "[*] Allowing loopback interface..."
iptables -A INPUT -i lo -j ACCEPT
iptables -A OUTPUT -o lo -j ACCEPT

# Allow established/related connections
echo "[*] Allowing established connections..."
iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT

# Allow SSH (port 22)
echo "[*] Allowing SSH (port 22)..."
iptables -A INPUT -p tcp --dport 22 -m conntrack --ctstate NEW -j ACCEPT

# Allow HTTP/HTTPS
echo "[*] Allowing HTTP/HTTPS (ports 80, 443)..."
iptables -A INPUT -p tcp --dport 80 -m conntrack --ctstate NEW -j ACCEPT
iptables -A INPUT -p tcp --dport 443 -m conntrack --ctstate NEW -j ACCEPT

# Allow ICMP (ping)
echo "[*] Allowing ICMP (ping)..."
iptables -A INPUT -p icmp --icmp-type echo-request -j ACCEPT

# Drop invalid packets
echo "[*] Dropping invalid packets..."
iptables -A INPUT -m conntrack --ctstate INVALID -j DROP

# Log dropped packets
echo "[*] Logging dropped packets..."
iptables -A INPUT -j LOG --log-prefix "[IPTABLES DROP] " --log-level 4

# Show current rules
echo ""
echo "============================================"
echo "[+] Current firewall rules:"
echo "============================================"
iptables -L -v -n

echo ""
echo "[+] Firewall configuration complete."
