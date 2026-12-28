#!/bin/bash
# install-windows-support.sh - Installation Wine / WinApps sur OwOs
# Documenté dans WINDOWS-SUPPORT.md. Lancer avec sudo.

set -u

[ "$(id -u)" != "0" ] && { echo "Lancez avec sudo : sudo bash install-windows-support.sh" >&2; exit 1; }

CHOIX="${1:-}"

if [ -z "$CHOIX" ] && command -v whiptail >/dev/null 2>&1; then
    CHOICE=$(whiptail --title "Support Windows" --radiolist "Quelle solution installer ?" 12 50 3 \
        wine "Wine uniquement" ON \
        winapps "WinApps uniquement" OFF \
        both "Les deux" OFF 3>&1 1>&2 2>&3)
    CHOIX="${CHOICE:-wine}"
elif [ -z "$CHOIX" ]; then
    read -r -p "Solution (wine, winapps, both) [wine] > " CHOIX
    CHOIX="${CHOIX:-wine}"
fi

apt-get update

case "$CHOIX" in
    wine)
        apt-get -y install wine wine64 winetricks
        # Appliquer la configuration OwOs si présente
        if [ -f /etc/owos/wine.reg ]; then
            regedit /etc/owos/wine.reg || echo "regedit indisponible : appliquer wine.reg dans ~/.wine manuellement"
        fi
        ;;
    winapps)
        apt-get -y install git xfreerdp
        if [ ! -d /opt/winapps ]; then
            git clone https://github.com/Fmstrat/winapps.git /opt/winapps
        fi
        ln -sf /opt/winapps/bin/winapps /usr/local/bin/winapps
        echo "Configurer ~/.config/winapps/winapps.conf (IP, user, pass) puis lancer : winapps"
        ;;
    both)
        apt-get -y install wine wine64 winetricks git xfreerdp
        if [ -f /etc/owos/wine.reg ]; then
            regedit /etc/owos/wine.reg || true
        fi
        if [ ! -d /opt/winapps ]; then
            git clone https://github.com/Fmstrat/winapps.git /opt/winapps
        fi
        ln -sf /opt/winapps/bin/winapps /usr/local/bin/winapps
        ;;
    *)
        echo "Choix inconnu : $CHOIX (wine, winapps, both)" >&2
        exit 1
        ;;
esac

echo "Support Windows installé ($CHOIX)."
