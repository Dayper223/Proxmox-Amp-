#!/bin/bash

### Konfiguration ###
CTID=101
HOSTNAME="amp"
PASSWORD="ampsecure123"
STORAGE="local-lvm"        # Passe ggf. an
DISK_SIZE="10G"
CPU_CORES=2
RAM_MB=2048
BRIDGE="vmbr0"
TEMPLATE="ubuntu-22.04-standard_22.04-1.tar.zst"  # Prüfe deinen Template-Namen
AMP_INSTALL_SCRIPT="https://getamp.sh"
######################

# Prüfen ob Container-ID frei ist
if pct status $CTID &>/dev/null; then
  echo "❌ CT $CTID existiert bereits. Bitte wähle eine andere ID."
  exit 1
fi

echo "📦 Erstelle LXC-Container $CTID..."

pct create $CTID /var/lib/vz/template/cache/$TEMPLATE \
  -hostname $HOSTNAME \
  -storage $STORAGE \
  -rootfs $DISK_SIZE \
  -memory $RAM_MB \
  -cores $CPU_CORES \
  -net0 name=eth0,bridge=$BRIDGE,ip=dhcp \
  -password $PASSWORD \
  -unprivileged 1 \
  -features nesting=1,fuse=1

pct start $CTID
echo "🚀 Container $CTID gestartet."

echo "⏳ Warte 10 Sekunden auf Netzwerk..."

sleep 10

echo "📥 Installiere AMP im Container..."

pct exec $CTID -- bash -c "apt update && apt install -y curl"
pct exec $CTID -- bash -c "bash <(curl -fsSL $AMP_INSTALL_SCRIPT)"

echo ""
echo "✅ Fertig! Du kannst dich jetzt per Konsole verbinden:"
echo "   pct console $CTID"
echo ""
echo "AMP Webinterface läuft standardmäßig auf Port 8080 innerhalb des Containers."
echo "Logge dich dort mit dem Benutzer 'admin' ein."
