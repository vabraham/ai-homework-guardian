#!/bin/bash

# Firewall configuration for Claude Code devcontainer
# This script restricts network access to only necessary services

# Check if running as root
if [ "$EUID" -ne 0 ]; then
  echo "Firewall script requires root privileges. Skipping firewall setup."
  echo "To enable firewall, run: sudo /usr/local/bin/init-firewall.sh"
  exit 0
fi

echo "Initializing firewall rules..."

# Flush existing rules
iptables -F
iptables -X

# Set default policies
iptables -P INPUT ACCEPT
iptables -P FORWARD DROP
iptables -P OUTPUT DROP

# Allow loopback traffic
iptables -A OUTPUT -o lo -j ACCEPT
iptables -A INPUT -i lo -j ACCEPT

# Allow established and related connections
iptables -A OUTPUT -m state --state ESTABLISHED,RELATED -j ACCEPT
iptables -A INPUT -m state --state ESTABLISHED,RELATED -j ACCEPT

# Allow DNS (port 53)
iptables -A OUTPUT -p udp --dport 53 -j ACCEPT
iptables -A OUTPUT -p tcp --dport 53 -j ACCEPT

# Allow HTTP/HTTPS for necessary services
iptables -A OUTPUT -p tcp --dport 80 -j ACCEPT
iptables -A OUTPUT -p tcp --dport 443 -j ACCEPT

# Allow SSH (port 22) for git operations
iptables -A OUTPUT -p tcp --dport 22 -j ACCEPT

# Allow specific domains (requires DNS resolution first)
# Anthropic API
iptables -A OUTPUT -d 54.0.0.0/8 -j ACCEPT
iptables -A OUTPUT -d 52.0.0.0/8 -j ACCEPT

# GitHub
iptables -A OUTPUT -d 140.82.112.0/20 -j ACCEPT
iptables -A OUTPUT -d 143.55.64.0/20 -j ACCEPT
iptables -A OUTPUT -d 185.199.108.0/22 -j ACCEPT
iptables -A OUTPUT -d 192.30.252.0/22 -j ACCEPT

# npm registry (registry.npmjs.org)
iptables -A OUTPUT -d 104.16.0.0/12 -j ACCEPT

# Allow ping (ICMP)
iptables -A OUTPUT -p icmp -j ACCEPT
iptables -A INPUT -p icmp -j ACCEPT

# Log dropped packets (optional, for debugging)
# iptables -A OUTPUT -j LOG --log-prefix "DROPPED OUTPUT: " --log-level 4

echo "Firewall rules initialized successfully!"

# Display current rules
echo "Current iptables rules:"
iptables -L -v -n