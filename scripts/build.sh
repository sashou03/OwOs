#!/bin/bash
# Script de build automatique OwOs ISO
# Ce script génère l'image ISO d'OwOs avec GNOME minimal optimisé

set -e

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

echo "[1/5] Nettoyage de l'environnement précédent..."
cd build
lb clean --purge

echo "[2/5] Configuration Live-Build..."
# live-config crée l'utilisateur live au démarrage avec les groupes OwOs
# (includes.chroot/etc/live/config.conf.d/10-user-setup.conf) => sudo sans mot de passe
# pour les commandes OwOs dès le premier boot.
# --debian-installer live : l'installeur copie le système de l'ISO sur le disque.
# Le préseed config/binary_debian-installer/preseed.cfg est repris par défaut (fr, disque entier).
lb config \
    --mode debian \
    --architectures amd64 \
    --distribution bookworm \
    --debian-installer live \
    --archive-areas "main contrib non-free non-free-firmware" \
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
