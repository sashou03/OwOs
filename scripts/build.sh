#!/bin/bash
# Script de build automatique OwOs ISO
# Ce script génère l'image ISO d'OwOs avec GNOME minimal optimisé

set -e

# live-build appelle debootstrap, mksquashfs, xorriso depuis /usr/sbin.
# Si le PATH est incomplet (su, cron, shell minimal), lb échoue avec
# "E: debootstrap - command not found".
case ":$PATH:" in
    *":/usr/sbin:"*) ;;
    *) export PATH="$PATH:/usr/sbin:/sbin" ;;
esac

echo "======================================"
echo "  OwOs Build Script - ISO Generator  "
echo "======================================"
echo ""

# Vérifier les dépendances
if ! command -v lb &> /dev/null; then
    echo "[ERREUR] live-build n'est pas installé."
    echo "Installez-le avec : apt install live-build"
    exit 1
fi

# gpgv est nécessaire à apt/debootstrap pour vérifier les signatures des dépôts.
# Sans lui, live-build échoue avec : "gpgv, gpgv2 or gpgv1 required for verification".
if ! command -v gpgv &> /dev/null; then
    echo "[ERREUR] gpgv absent (apt ne peut pas vérifier les signatures des dépôts)."
    echo "Installez-le : apt install -y gnupg gpgv debootstrap"
    exit 1
fi

# Outils appelés par live-build pendant le bootstrap et la génération de l'ISO.
missing=""
for tool in debootstrap mksquashfs xorriso; do
    command -v "$tool" >/dev/null 2>&1 || missing="$missing $tool"
done
if [ -n "$missing" ]; then
    echo "[ERREUR] outil(s) absent(s) :$missing"
    echo "Installez-les : apt install -y debootstrap squashfs-tools xorriso dpkg-dev"
    exit 1
fi

# /dev/null doit être accessible en écriture (apt-key et les scripts l'utilisent).
if ! ls /dev/null >/dev/null 2>&1 || [ ! -w /dev/null ]; then
    echo "[ERREUR] /dev/null absent ou non accessible."
    echo "Créez-le (en root) : mknod -m 666 /dev/null c 1 3"
    exit 1
fi

echo "[1/5] Nettoyage de l'environnement précédent..."
cd build
lb clean --purge

echo "[2/5] Configuration Live-Build..."
# live-config crée l'utilisateur live au démarrage avec les groupes OwOs
# (includes.chroot/etc/live/config.conf.d/10-user-setup.conf) => sudo sans mot de passe
# pour les commandes OwOs dès le premier boot.
# --debian-installer live : l'installeur copie le système de l'ISO sur le disque.
# Le préseed config/binary_debian-installer/preseed.cfg est repris par défaut (fr, disque entier).
# --debootstrap-options "--include=gpgv,..." : gpgv doit être présent dans le chroot
# dès la base, sinon l'apt du chroot refuse les dépôts signés
# ("gpgv, gpgv2 or gpgv1 required for verification") et live-build échoue.
# Si le build refuse encore les signatures, ajouter --apt-secure false (déprécié).
lb config \
    --mode debian \
    --architectures amd64 \
    --distribution bookworm \
    --debian-installer live \
    --archive-areas "main contrib non-free non-free-firmware" \
    --debootstrap-options "--include=gpgv,apt-utils,ca-certificates" \
    --bootappend-live "boot=live components locales=fr_FR.UTF-8 keyboard-layouts=fr timezone=Europe/Paris quiet splash" \
    --iso-application "OwOs" \
    --iso-volume "OwOs-0.1.0"

echo "[3/5] Copie des fichiers de configuration..."
# Les fichiers dans build/config sont déjà en place grâce au repo

echo "[4/5] Génération de l'ISO (cela peut prendre 10-30 min)..."
lb build

echo "[5/5] ISO générée avec succès!"
echo ""
echo "Fichier ISO : live-image-amd64.hybrid.iso (dans le dossier build/)"
echo ""
echo "Pour tester :"
echo "  qemu-system-x86_64 -cdrom live-image-amd64.hybrid.iso -m 2G"
echo ""
echo "Pour graver sur clé USB :"
echo "  dd if=live-image-amd64.hybrid.iso of=/dev/sdX bs=4M status=progress"
echo ""

# [6/6] Intégration du support Windows
echo "[6/6] Ajout du support Windows (Wine + WinApps)..."

# Copier le script d'installation Windows
mkdir -p config/includes.chroot/usr/local/bin
cp ../scripts/install-windows-support.sh config/includes.chroot/usr/local/bin/
chmod +x config/includes.chroot/usr/local/bin/install-windows-support.sh

# Copier la configuration Wine
mkdir -p config/includes.chroot/etc/owos
cp ../scripts/wine.reg config/includes.chroot/etc/owos/

echo "Support Windows intégré !"
echo "Les utilisateurs pourront installer Wine/WinApps via : sudo install-windows-support.sh"
echo ""
