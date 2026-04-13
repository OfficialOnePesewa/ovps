#!/bin/bash
# ============================================================
#   OPZIVPN - ZIVPN UDP Installer
#   GitHub  : https://github.com/OfficialOnePesewa/opudp
#   Admin   : @OfficialOnePesewa
#   Binary  : zahidbd2/udp-zivpn v1.4.9
# ============================================================
# Install command:
# wget -O zi.sh https://raw.githubusercontent.com/OfficialOnePesewa/opudp/main/zi.sh; sudo chmod +x zi.sh; sudo ./zi.sh
# ============================================================

# --- Colors ---
C="\e[1;36m"
G="\e[1;32m"
R="\e[1;31m"
Y="\e[1;33m"
M="\e[1;35m"
W="\e[1;37m"
NC="\e[0m"
BOLD="\e[1m"

# ============================================================
# BANNER
# ============================================================
clear
echo -e "${C}${BOLD}=====================================================================${NC}"
echo -e "${G}${BOLD}   ██████╗ ██████╗ ███████╗██╗██╗   ██╗██████╗ ███╗   ██╗          ${NC}"
echo -e "${G}${BOLD}  ██╔═══██╗██╔══██╗╚════██║██║██║   ██║██╔══██╗████╗  ██║          ${NC}"
echo -e "${G}${BOLD}  ██║   ██║██████╔╝    ██╔╝██║██║   ██║██████╔╝██╔██╗ ██║          ${NC}"
echo -e "${G}${BOLD}  ██║   ██║██╔═══╝    ██╔╝ ██║╚██╗ ██╔╝██╔═══╝ ██║╚████║          ${NC}"
echo -e "${G}${BOLD}  ╚██████╔╝██║        ██║  ██║ ╚████╔╝ ██║     ██║ ╚███║          ${NC}"
echo -e "${G}${BOLD}   ╚═════╝ ╚═╝        ╚═╝  ╚═╝  ╚═══╝  ╚═╝     ╚═╝  ╚══╝          ${NC}"
echo -e "${Y}${BOLD}        ██████╗  █████╗ ███╗   ██╗███████╗██╗                      ${NC}"
echo -e "${Y}${BOLD}        ██╔══██╗██╔══██╗████╗  ██║██╔════╝██║                      ${NC}"
echo -e "${Y}${BOLD}        ██████╔╝███████║██╔██╗ ██║█████╗  ██║                      ${NC}"
echo -e "${Y}${BOLD}        ██╔═══╝ ██╔══██║██║╚████║██╔══╝  ██║                      ${NC}"
echo -e "${Y}${BOLD}        ██║     ██║  ██║██║ ╚███║███████╗███████╗                  ${NC}"
echo -e "${Y}${BOLD}        ╚═╝     ╚═╝  ╚═╝╚═╝  ╚══╝╚══════╝╚══════╝                  ${NC}"
echo -e "${C}${BOLD}=====================================================================${NC}"
echo -e "${M}        ZIVPN UDP Installer — @OfficialOnePesewa${NC}"
echo -e "${C}${BOLD}=====================================================================${NC}"
echo ""

# ============================================================
# ROOT CHECK
# ============================================================
if [ "$EUID" -ne 0 ]; then
    echo -e "${R}Error: Please run as root.${NC}"
    echo -e "${Y}  sudo su  then run the command again.${NC}"
    exit 1
fi

# ============================================================
# OS DETECTION - Debian & Ubuntu any version
# ============================================================
PKG_MANAGER="apt-get"
command -v apt &>/dev/null && PKG_MANAGER="apt"

if grep -qi "debian\|ubuntu" /etc/os-release 2>/dev/null; then
    OS_NAME=$(grep "^PRETTY_NAME" /etc/os-release | cut -d '"' -f2)
    echo -e "${G}  OS : ${W}${OS_NAME}${NC}"
else
    echo -e "${Y}  Warning: Optimized for Debian/Ubuntu. Proceeding anyway...${NC}"
fi
echo ""

# ============================================================
# STEP 1 - Update system
# ============================================================
echo -e "${Y}[1/7] Updating system packages...${NC}"
$PKG_MANAGER update -y -qq &>/dev/null
$PKG_MANAGER upgrade -y -qq &>/dev/null
$PKG_MANAGER install -y curl wget openssl jq iptables -qq &>/dev/null
echo -e "${G}      Done.${NC}"

# ============================================================
# STEP 2 - Stop existing ZIVPN if running
# ============================================================
echo -e "${Y}[2/7] Stopping existing ZIVPN service (if any)...${NC}"
systemctl stop zivpn.service 2>/dev/null
systemctl disable zivpn.service 2>/dev/null
echo -e "${G}      Done.${NC}"

# ============================================================
# STEP 3 - Download ZIVPN UDP binary
# ============================================================
echo -e "${Y}[3/7] Downloading ZIVPN UDP binary...${NC}"
wget -q --show-progress \
    https://github.com/zahidbd2/udp-zivpn/releases/download/udp-zivpn_1.4.9/udp-zivpn-linux-amd64 \
    -O /usr/local/bin/zivpn
chmod +x /usr/local/bin/zivpn
echo -e "${G}      Binary installed at /usr/local/bin/zivpn${NC}"

# ============================================================
# STEP 4 - Config + SSL cert setup
# ============================================================
echo -e "${Y}[4/7] Setting up config and SSL certificates...${NC}"
mkdir -p /etc/zivpn
touch /etc/zivpn/users.db

# Download config from OfficialOnePesewa/opudp
wget -q -O /etc/zivpn/config.json \
    https://raw.githubusercontent.com/OfficialOnePesewa/opudp/main/config.json

# If download fails, write default config inline
if [ ! -s /etc/zivpn/config.json ]; then
    cat > /etc/zivpn/config.json <<'EOF'
{
  "listen": ":5667",
  "cert": "/etc/zivpn/zivpn.crt",
  "key": "/etc/zivpn/zivpn.key",
  "obfs": "zivpn",
  "auth": {
    "mode": "passwords",
    "config": []
  }
}
EOF
fi

# Generate self-signed SSL certificate
openssl req -new -newkey rsa:4096 -days 3650 -nodes -x509 \
    -subj "/C=GH/ST=Accra/L=Accra/O=OfficialOnePesewa/OU=OPZIVPN/CN=opzivpn" \
    -keyout "/etc/zivpn/zivpn.key" \
    -out  "/etc/zivpn/zivpn.crt" 2>/dev/null

echo -e "${G}      Config and SSL cert ready.${NC}"

# ============================================================
# STEP 5 - Kernel tuning for UDP performance
# ============================================================
echo -e "${Y}[5/7] Applying UDP performance tuning...${NC}"
sysctl -w net.core.rmem_max=16777216    &>/dev/null
sysctl -w net.core.wmem_max=16777216    &>/dev/null
sysctl -w net.ipv4.udp_rmem_min=8192   &>/dev/null
sysctl -w net.ipv4.udp_wmem_min=8192   &>/dev/null
sysctl -w net.core.netdev_max_backlog=5000 &>/dev/null

# Persist tuning across reboots
cat >> /etc/sysctl.conf <<'EOF'
# OPZIVPN UDP tuning
net.core.rmem_max=16777216
net.core.wmem_max=16777216
net.ipv4.udp_rmem_min=8192
net.ipv4.udp_wmem_min=8192
net.core.netdev_max_backlog=5000
EOF
echo -e "${G}      Done.${NC}"

# ============================================================
# STEP 6 - Systemd service
# ============================================================
echo -e "${Y}[6/7] Creating ZIVPN systemd service...${NC}"
cat > /etc/systemd/system/zivpn.service <<'EOF'
[Unit]
Description=OPZIVPN UDP Server — OfficialOnePesewa
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=/etc/zivpn
ExecStart=/usr/local/bin/zivpn server -c /etc/zivpn/config.json
Restart=always
RestartSec=3
Environment=ZIVPN_LOG_LEVEL=info
CapabilityBoundingSet=CAP_NET_ADMIN CAP_NET_BIND_SERVICE CAP_NET_RAW
AmbientCapabilities=CAP_NET_ADMIN CAP_NET_BIND_SERVICE CAP_NET_RAW
NoNewPrivileges=true

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable zivpn.service &>/dev/null
systemctl start zivpn.service
sleep 2

if systemctl is-active --quiet zivpn.service; then
    echo -e "${G}      ZIVPN service started successfully.${NC}"
else
    echo -e "${R}      Warning: ZIVPN service did not start. Check: journalctl -u zivpn${NC}"
fi

# ============================================================
# STEP 7 - Firewall (UFW + iptables)
# ============================================================
echo -e "${Y}[7/7] Configuring firewall...${NC}"

# Detect main network interface
IFACE=$(ip -4 route ls | grep default | grep -Po '(?<=dev )(\S+)' | head -1)
[ -z "$IFACE" ] && IFACE="eth0"

# iptables NAT — redirect UDP 6000-19999 to 5667
iptables -t nat -D PREROUTING -i "$IFACE" -p udp --dport 6000:19999 -j DNAT --to-destination :5667 2>/dev/null
iptables -t nat -A PREROUTING -i "$IFACE" -p udp --dport 6000:19999 -j DNAT --to-destination :5667

# iptables INPUT rules
iptables -I INPUT -p udp --dport 5667        -j ACCEPT
iptables -I INPUT -p tcp --dport 5667        -j ACCEPT
iptables -I INPUT -p udp --dport 6000:19999  -j ACCEPT
iptables -I FORWARD -j ACCEPT

# UFW rules
if command -v ufw &>/dev/null; then
    ufw allow 5667/udp   &>/dev/null
    ufw allow 5667/tcp   &>/dev/null
    ufw allow 6000:19999/udp &>/dev/null
    ufw reload &>/dev/null
fi

# Save iptables rules (persist across reboot)
if command -v iptables-save &>/dev/null; then
    if [ -d /etc/iptables ]; then
        iptables-save > /etc/iptables/rules.v4 2>/dev/null
    else
        mkdir -p /etc/iptables
        iptables-save > /etc/iptables/rules.v4 2>/dev/null
    fi
fi
echo -e "${G}      Firewall configured. Ports 5667 + 6000-19999/udp open.${NC}"

# ============================================================
# INSTALL OPZIVPN PANEL (ovps)
# ============================================================
echo ""
echo -e "${Y}Installing OPZIVPN management panel...${NC}"
wget -qO /usr/local/bin/ovps \
    https://raw.githubusercontent.com/OfficialOnePesewa/opudp/main/ovps
chmod +x /usr/local/bin/ovps
echo -e "${G}Panel installed. Type ${W}${BOLD}ovps${NC}${G} to manage your server.${NC}"

# ============================================================
# CLEANUP
# ============================================================
rm -f zi.sh zi.* 2>/dev/null

# ============================================================
# DONE
# ============================================================
echo ""
echo -e "${C}${BOLD}=====================================================================${NC}"
echo -e "${G}${BOLD}        OPZIVPN UDP INSTALLATION COMPLETE!${NC}"
echo -e "${C}${BOLD}=====================================================================${NC}"
echo ""

# Get server IP for display
IP=$(curl -4 -s --max-time 10 "https://ipapi.io/ip" 2>/dev/null \
  || curl -4 -s --max-time 10 "http://ip-api.com/json/" | grep -oP '"query":"\K[^"]+' 2>/dev/null \
  || echo "your-server-ip")

echo -e "  ${M}Admin       : ${W}@OfficialOnePesewa${NC}"
echo -e "  ${M}GitHub      : ${W}https://github.com/OfficialOnePesewa/opudp${NC}"
echo -e "  ${M}Server IP   : ${W}${IP}${NC}"
echo -e "  ${M}Listen Port : ${W}5667${NC}"
echo -e "  ${M}NAT Range   : ${W}6000 - 19999${NC}"
echo ""
echo -e "  ${Y}Type ${W}${BOLD}ovps${NC}${Y} to open the management panel.${NC}"
echo -e "  ${Y}Add users from the panel — no passwords set by default.${NC}"
echo ""
echo -e "${C}${BOLD}=====================================================================${NC}"
echo ""

exec ovps
