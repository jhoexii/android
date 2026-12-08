
cat > "$HOME/install.sh" <<'TERMUX'
#!/data/data/com.termux/files/usr/bin/bash

set -Eeuo pipefail

trap 'echo; echo "INSTALLATION FAILED sa line $LINENO"' ERR

echo "========================================"
echo " JHOELSOFT - TERMUX BITVISE INSTALLER"
echo "========================================"

echo
echo "[1/6] Updating Termux packages..."

pkg update -y
pkg upgrade -y
pkg install proot-distro -y

echo
echo "[2/6] Checking Ubuntu installation..."

if proot-distro login ubuntu -- /bin/true >/dev/null 2>&1; then
    echo "Ubuntu is already installed."
else
    echo "Installing Ubuntu..."
    proot-distro install ubuntu
fi

echo
echo "[3/6] Installing Ubuntu SSH packages..."

proot-distro login ubuntu -- bash -s <<'UBUNTU'
set -Eeuo pipefail
export DEBIAN_FRONTEND=noninteractive

echo "Updating Ubuntu..."
apt-get update

echo "Installing OpenSSH..."
apt-get install -y openssh-server sudo nano python3

echo
echo "[4/6] Creating SSH users..."

if ! id jhoel >/dev/null 2>&1; then
    useradd -m -s /bin/bash jhoel
fi

echo 'jhoel:1234' | chpasswd
usermod -aG sudo jhoel

echo 'root:1234' | chpasswd

echo
echo "[5/6] Configuring SSH server..."

mkdir -p /run/sshd
mkdir -p /etc/ssh

ssh-keygen -A

# Write a clean SSH configuration.
# No sed conversion or CRLF-sensitive configuration editing.
cat > /etc/ssh/sshd_config <<'SSH'
Port 2222
AddressFamily any
ListenAddress 0.0.0.0

PermitRootLogin yes
PasswordAuthentication yes
KbdInteractiveAuthentication no
PubkeyAuthentication yes
UsePAM no
PermitEmptyPasswords no

X11Forwarding no
PrintMotd no
Subsystem sftp /usr/lib/openssh/sftp-server
SSH

echo
echo "Checking SSH configuration..."

 /usr/sbin/sshd -t

echo "SSH configuration is valid."

echo
echo "[6/6] Starting SSH server..."

if pgrep -x sshd >/dev/null 2>&1; then
    echo "SSH server already running."
else
    /usr/sbin/sshd
fi

sleep 2

if pgrep -x sshd >/dev/null 2>&1; then
    echo "SSH SERVER RUNNING."
else
    echo "ERROR: SSH server failed to start."
    exit 1
fi

echo
echo "========================================"
echo " UBUNTU BITVISE SETUP COMPLETED"
echo "========================================"
echo "Root username : root"
echo "Root password : 1234"
echo "User username : jhoel"
echo "User password : 1234"
echo "SSH port      : 2222"
echo "========================================"

UBUNTU

echo
echo "========================================"
echo " JHOELSOFT INSTALLATION COMPLETED"
echo "========================================"
echo
echo "Ubuntu SSH server is configured."
echo "SSH port: 2222"
echo
echo "Get phone IP using:"
echo "ip -4 addr show wlan0"
echo
echo "Connect using Bitvise:"
echo "Host: PHONE-IP"
echo "Port: 2222"
echo "Username: root"
echo "Password: 1234"
echo "========================================"
TERMUX

chmod +x "$HOME/install.sh"

echo
echo "Installer created successfully:"
echo "$HOME/install.sh"
echo
echo "Starting installer..."
bash "$HOME/install.sh"
