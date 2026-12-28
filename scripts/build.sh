#!/bin/bash
# Script de build automatique OwOs ISO
# ISO légère (~600 Mo) : le setup est le debian-installer en mode texte.
# Les environnements de bureau ne sont pas embarqués : ils sont installés après
# l'installation par l'assistant OwOs (questionnaire 11 questions + score).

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
# Objectif ISO : le setup est le debian-installer en MODE TEXTE (aucun choix
# d'environnement). Apres l'installation, au premier login, l'assistant OwOs lance le
# questionnaire (11 questions), calcule l'environnement et l'installe (owos-apply).
# --debian-installer netinst : l'ISO demarre sur l'installeur texte de Debian.
# Le preseed config/binary_debian-installer/preseed.cfg fournit les reponses
# (fr, clavier fr, Europe/Paris, disque entier) et installe OwOs dans le systeme cible.
# --debootstrap-options "--include=gpgv,..." : gpgv doit etre present dans le chroot
# des la base, sinon l'apt du chroot refuse les depots signes.
# Si live-build refuse "netinst" pour trixie, verifier :
#   ls /usr/share/live/build/data/installer/amd64/
# et remettre --debian-installer live (l'ISO demarre alors sur la session live).
lb config \
    --mode debian \
    --architectures amd64 \
    --distribution trixie \
    --debian-installer netinst \
    --archive-areas "main contrib non-free non-free-firmware" \
    --debootstrap-options "--include=gpgv,apt-utils,ca-certificates" \
    --bootappend-live "boot=live components locales=fr_FR.UTF-8 keyboard-layouts=fr timezone=Europe/Paris quiet splash" \
    --bootappend-install "auto-install/enable=true locales=fr_FR.UTF-8 keyboard-layouts=fr timezone=Europe/Paris" \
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
