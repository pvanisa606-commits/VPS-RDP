clear
date
sleep 0.2
clear
#!/bin/bash
# HOZOO MD - REAL RDP SERVER DEPLOYMENT
# PROTOCOL: RDP (Remote Desktop Protocol) PORT 3389

clear
echo "========================================"
echo "   HOZOO MD REAL RDP DEPLOYMENT"
echo "   PROTOCOL: RDP (PORT 3389)"
echo "========================================"

# GET ACTUAL PUBLIC IP
PUBLIC_IP=$(curl -s ifconfig.io 2>/dev/null || curl -s icanhazip.com 2>/dev/null || curl -s ip.sb 2>/dev/null)

echo "[+] ACTUAL PUBLIC IP: $PUBLIC_IP"
echo "[+] RDP PORT: 3389"
echo "[+] RDP USER: root"
echo "[+] RDP PASSWORD: 12345Buyer"
echo "========================================"

# UPDATE SYSTEM
echo "[*] Updating system..."
sudo apt update -y && sudo apt upgrade -y

# INSTALL XFCE DESKTOP
echo "[*] Installing XFCE Desktop..."
sudo apt install -y xfce4 xfce4-goodies dbus-x11 x11-xserver-utils xorg

# INSTALL XRDP
echo "[*] Installing xrdp..."
sudo apt install -y xrdp

# CONFIGURE XRDP
echo "[*] Configuring xrdp..."
sudo systemctl stop xrdp
sudo sed -i 's/port=3389/port=3389/g' /etc/xrdp/xrdp.ini
sudo sed -i 's/max_bpp=32/max_bpp=24/g' /etc/xrdp/xrdp.ini
sudo sed -i 's/security_layer=negotiate/security_layer=rdp/g' /etc/xrdp/xrdp.ini
sudo sed -i 's/crypt_level=high/crypt_level=none/g' /etc/xrdp/xrdp.ini

# CONFIGURE XRDP SESSION
echo "[*] Setting XFCE as default session..."
echo "startxfce4" > ~/.xsession
sudo bash -c 'echo "startxfce4" > /etc/skel/.xsession'
sudo update-alternatives --set x-session-manager /usr/bin/xfce4-session

# FIX XRDP SESSION ISSUE
sudo bash -c 'cat > /etc/xrdp/startwm.sh << "EOF"
#!/bin/sh
if [ -r /etc/default/locale ]; then
    . /etc/default/locale
    export LANG LANGUAGE
fi
unset SESSION_MANAGER
unset DBUS_SESSION_BUS_ADDRESS
startxfce4
EOF'

sudo chmod +x /etc/xrdp/startwm.sh

# ENABLE ROOT LOGIN
sudo sed -i 's/#Port 22/Port 22/g' /etc/ssh/sshd_config
sudo sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/g' /etc/ssh/sshd_config
sudo sed -i 's/PermitRootLogin prohibit-password/PermitRootLogin yes/g' /etc/ssh/sshd_config
sudo systemctl restart sshd

# SET ROOT PASSWORD
echo "root:12345Buyer" | sudo chpasswd

# RESTART XRDP
echo "[*] Restarting xrdp..."
sudo systemctl enable xrdp
sudo systemctl restart xrdp

# VERIFY SERVICE
sleep 3
if systemctl is-active --quiet xrdp; then
    echo "[+] xrdp service running"
else
    echo "[!] xrdp failed - force start"
    sudo /etc/init.d/xrdp restart
fi

# OPEN FIREWALL PORTS
echo "[*] Configuring firewall..."
sudo apt install -y ufw
sudo ufw allow 3389/tcp 2>/dev/null
sudo ufw allow 22/tcp 2>/dev/null
echo "y" | sudo ufw enable 2>/dev/null || true
sudo iptables -I INPUT -p tcp --dport 3389 -j ACCEPT
sudo iptables -I INPUT -p tcp --dport 22 -j ACCEPT

# DISPLAY ACCESS INFO
echo ""
echo "========================================"
echo "   HOZOO MD RDP CREDENTIALS"
echo "========================================"
echo "   PUBLIC IP     : $PUBLIC_IP"
echo "   RDP PORT      : 3389"
echo "   USERNAME      : root"
echo "   PASSWORD      : 12345Buyer"
echo "========================================"
echo ""
echo "[+] CONNECT USING WINDOWS REMOTE DESKTOP"
echo "[+] IP ADDRESS: $PUBLIC_IP"
echo "[+] USER: root"
echo "[+] PASS: 12345Buyer"
echo ""
echo "========================================"

# SAVE CREDENTIALS
cat > ~/hozoo_rdp_creds.txt << CREDS
========================================
HOZOO MD RDP ACCESS
========================================
Date: $(date)
Public IP: $PUBLIC_IP
RDP Port: 3389
Username: root
Password: 12345Buyer
========================================
CREDS

# CHECK RDP PORT
echo "[*] Checking port 3389..."
netstat -tlnp 2>/dev/null | grep 3389 || ss -tlnp | grep 3389

echo ""
echo "IP PUBLIK: $PUBLIC_IP"
echo "PASSWORD: 12345Buyer"
echo "RDP PORT: 3389"
echo ""
echo "CARA CONNECT:"
echo "1. Buka Remote Desktop Connection di Windows"
echo "2. Masukkan IP: $PUBLIC_IP"
echo "3. Username: root"
echo "4. Password: 12345Buyer"
echo ""
echo "CONNECT NOW - RDP ASLI BUKAN VNC"
