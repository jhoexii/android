#!/data/data/com.termux/files/usr/bin/bash

set -Eeuo pipefail

LOG="$HOME/bitvise-install.log"
exec > >(tee -a "$LOG") 2>&1

trap 'echo; echo "INSTALLATION FAILED sa line $LINENO"; echo "Tingnan ang log: $LOG"' ERR

echo "========================================"
echo " JHOELSOFT - TERMUX BITVISE INSTALLER"
echo "========================================"

echo "[1/5] Updating Termux..."
pkg update -y
pkg upgrade -y
pkg install proot-distro -y

echo "[2/5] Checking Ubuntu..."

if ! proot-distro login ubuntu -- /bin/true >/dev/null 2>&1; then
    echo "Installing Ubuntu..."
    proot-distro install ubuntu
else
    echo "Ubuntu is already installed."
fi

echo "[3/5] Configuring Ubuntu SSH..."

proot-distro login ubuntu -- bash -s <<'UBUNTU'
set -Eeuo pipefail
export DEBIAN_FRONTEND=noninteractive

apt-get update
apt-get install -y openssh-server sudo nano

echo "[4/5] Creating SSH user..."

if ! id jhoel >/dev/null 2>&1; then
    useradd -m -s /bin/bash jhoel
fi

echo 'jhoel:1234' | chpasswd
usermod -aG sudo jhoel

echo 'root:1234' | chpasswd

echo "[5/5] Configuring SSH..."

mkdir -p /run/sshd
ssh-keygen -A

# Dedicated SSH configuration
cat > /etc/ssh/sshd_config.d/00-jhoelsoft.conf <<'SSH'
Port 2222
ListenAddress 0.0.0.0
PermitRootLogin yes
PasswordAuthentication yes
KbdInteractiveAuthentication no
UsePAM no
PubkeyAuthentication yes
SSH

# Ensure the main configuration includes the drop-in directory.
if ! grep -qE '^[[:space:]]*Include[[:space:]]+/etc/ssh/sshd_config.d/\*.conf' /etc/ssh/sshd_config; then
    sed -i '1i Include /etc/ssh/sshd_config.d/*.conf' /etc/ssh/sshd_config
fi

/usr/sbin/sshd -t

echo
echo "SSH CONFIGURATION OK"
echo "Root username: root"
echo "Root password: 1234"
echo "User username: jhoel"
echo "User password: 1234"
echo "SSH port: 2222"
UBUNTU

echo
echo "========================================"
echo " INSTALLATION COMPLETED"
echo "========================================"
echo "Log file: $LOG"
echo
echo "Next: start SSH using:"
echo "proot-distro login ubuntu"
echo "mkdir -p /run/sshd"
echo "/usr/sbin/sshd"
echo
echo "Get phone IP using:"
echo "ip addr"
echo "========================================"
