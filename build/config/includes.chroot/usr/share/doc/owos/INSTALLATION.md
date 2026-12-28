# 🚀 Guide d'Installation et de Test OwOs

Ce guide complet vous permettra de construire et tester OwOs de A à Z.

## 💻 Prérequis

### Matériel requis :
- **CPU** : 2 cœurs minimum (4 cœurs recommandés)
- **RAM** : 4 Go minimum (8 Go recommandés)
- **Disque** : 20 Go d'espace libre
- **Connexion Internet** : Stable et rapide

### Environnement de build :
Vous pouvez construire OwOs sur :
- ✅ **Debian 13 (Trixie)** - Recommandé (l'ISO cible est Debian 13)
- ✅ **Ubuntu 24.04**
- ✅ **Proxmox LXC** (conteneur Debian)
- ❌ **Windows/macOS** (utilisez une VM Linux)

---

## 🛠️ Étape 1 : Préparer l'environnement

### Sur Debian/Ubuntu (bare metal ou VM) :

```bash
# Mettre à jour le système
sudo apt update && sudo apt upgrade -y

# Installer les dépendances
sudo apt install -y git live-build debootstrap xorriso squashfs-tools syslinux-common isolinux gnupg

# Vérifier l'installation
lb --version
```

### Sur Proxmox (conteneur LXC) :

1. **Créer un conteneur Debian 12** :
   - Template : `debian-12-standard`
   - RAM : 4096 Mo minimum
   - Disque : 20 Go
   - **Important** : Activer "Nesting" et "FUSE" dans les options

2. **Se connecter au conteneur** :
```bash
pct enter <ID_CONTENEUR>
```

3. **Installer les dépendances** :
```bash
apt update && apt upgrade -y
apt install -y git live-build debootstrap xorriso squashfs-tools syslinux-common isolinux gnupg
```

4. **Vérifier deux points bloquants dans un conteneur LXC** :
```bash
command -v gpgv      # doit afficher /usr/bin/gpgv (sinon : apt install -y gnupg gpgv)
ls -l /dev/null      # doit exister et être accessible en écriture
mknod -m 666 /dev/null c 1 3   # si absent
```
Sans `gpgv`, `apt` refuse les dépôts signés : `E: gpgv, gpgv2 or gpgv1 required for verification` et live-build échoue. Sans `/dev/null`, les scripts apt-key écrivent : `cannot create /dev/null: Permission denied`.

**Important** : `gpgv` doit être présent **dans le chroot en construction**, pas seulement dans le conteneur. C'est le rôle de l'option du build : `--debootstrap-options "--include=gpgv,apt-utils,ca-certificates"` (déjà dans `scripts/build.sh`). Si les signatures sont toujours refusées, ajouter `--apt-secure false` à `lb config` (contournement, à éviter en production).

---

## 📋 Étape 2 : Cloner le dépôt

```bash
# Se placer dans le répertoire de travail
cd /root  # ou ~/

# Cloner le dépôt OwOs
git clone https://github.com/sashou03/OwOs.git

# Entrer dans le répertoire
cd OwOs

# Vérifier le contenu
ls -la
```

Vous devriez voir :
```
branding/
build/
scripts/
README.md
WINDOWS-SUPPORT.md
INSTALLATION.md
```

---

## ⚡ Étape 3 : Construire l'ISO

### Méthode automatique (recommandée) :

```bash
# Rendre le script exécutable
chmod +x scripts/build.sh

# Lancer la construction
bash scripts/build.sh
```

### Ce que fait le script :
1. ✅ Nettoie l'environnement précédent
2. ✅ Configure Live-Build
3. ✅ Copie les fichiers de configuration
4. ✅ Intègre le branding OwOs
5. ✅ Ajoute le support Windows
6. ✅ Génère l'ISO

### Temps de construction :
- **Première fois** : 10-30 minutes (selon votre connexion)
- **Reconstructions** : 5-15 minutes

### Suivre la progression :
```bash
# Le script affiche les étapes :
[1/5] Nettoyage de l'environnement précédent...
[2/5] Configuration Live-Build...
[3/5] Copie des fichiers de configuration...
[4/5] Génération de l'ISO (cela peut prendre 10-30 min)...
[5/5] ISO généré avec succès!
[6/6] Ajout du support Windows (Wine + WinApps)...
```

---

## 📦 Étape 4 : Récupérer l'ISO

### Trouver l'ISO généré :

```bash
# L'ISO se trouve dans :
ls -lh build/live-image-amd64.hybrid.iso

# Vérifier la taille (environ 800 Mo - 1.5 Go)
du -h build/live-image-amd64.hybrid.iso

# Renommer pour la version 0.1.0
cp build/live-image-amd64.hybrid.iso OwOs-0.1.0.iso
sha256sum OwOs-0.1.0.iso > OwOs-0.1.0.iso.sha256
```

### Publier la release 0.1.0 (version à télécharger)

Depuis la machine Debian (avec `gh` installé et authentifié) :

```bash
sudo apt install -y gh   # si absente
gh release create v0.1.0 OwOs-0.1.0.iso OwOs-0.1.0.iso.sha256 \
  --title "OwOs 0.1.0" \
  --notes "OwOs 0.1.0 : ISO live préconfigurée (assistant, Brave, Craft, installeur inclus)."
```

Sans `gh`, via l'API GitHub (le script `scripts/attach-iso-release.sh` crée la release si besoin et attache l'ISO + l'empreinte) :

```bash
GITHUB_TOKEN=github_pat_xxx ./scripts/attach-iso-release.sh OwOs-0.1.0.iso
```

Le token doit avoir la permission **Contents : Read and write** sur `sashou03/OwOs` (sinon l'API renvoie `403 Resource not accessible by personal access token`).

Sans `gh` et sans token, via l'interface web : https://github.com/sashou03/OwOs/releases/new → tag `v0.1.0`, titre `OwOs 0.1.0`, joindre `OwOs-0.1.0.iso`. Les utilisateurs téléchargent depuis https://github.com/sashou03/OwOs/releases/latest.

### Copier l'ISO depuis Proxmox :

```bash
# Depuis votre machine locale (remplacez 100 par l'ID de votre conteneur)
scp root@proxmox-ip:/var/lib/lxc/100/rootfs/root/OwOs/build/live-image-amd64.hybrid.iso ~/OwOs.iso
```

### Ou utiliser l'interface Proxmox :
1. Copier l'ISO vers `/var/lib/vz/template/iso/`
2. Accéder via l'interface web Proxmox

---

## 🧪 Étape 5 : Tester en VM

### Option A : VirtualBox

1. **Créer une nouvelle VM** :
   - Nom : OwOs Test
   - Type : Linux
   - Version : Debian (64-bit)
   - RAM : 2048 Mo minimum
   - Disque : 20 Go (optionnel pour test Live)

2. **Configuration** :
   - Système > Activer EFI
   - Stockage > Contrôleur IDE > Ajouter l'ISO
   - Affichage > Mémoire vidéo : 128 Mo
   - Accélération 3D : Activée

3. **Démarrer la VM**

### Option B : Proxmox VM

```bash
# Créer une VM depuis l'interface web :
# - OS : OwOs ISO
# - CPU : 2 cœurs
# - RAM : 2048 Mo
# - Disque : 20 Go
# - BIOS : UEFI
```

### Option C : QEMU (ligne de commande)

```bash
# Test rapide en mode Live
qemu-system-x86_64 \
  -enable-kvm \
  -m 2048 \
  -cdrom build/live-image-amd64.hybrid.iso \
  -boot d
```

---

## ✅ Étape 6 : Premier démarrage

### Au démarrage de l'ISO :

1. **Menu de boot** :
   - Sélectionner : `Install` (debian-installer en mode texte)
   - Appuyer sur Entrée

2. **Installateur en mode texte** :
   - Le préseed répond automatiquement : français, clavier AZERTY, Europe/Paris, partitionnement guidé disque entier
   - Écrans interactifs restants : mot de passe root, création du premier utilisateur, choix du miroir
   - En fin d'installation, le `late_command` du préseed copie OwOs dans le système installé (scripts `/usr/local/bin`, sudoers, autostart, `/etc/owos`) : `/var/log/owos-install.log` confirme les fichiers

3. **Premier boot sur le disque (pas de bureau)** :
   - Login `root` sur la console tty1
   - `/etc/profile.d/owos-first-run.sh` lance l'assistant : `info-pc`, questionnaire whiptail **11 questions** (dont « quel système utilises-tu aujourd'hui ? »), score, confirmation
   - `owos-apply` télécharge et installe la tâche du bureau choisi (`task-gnome-desktop`...), Brave, le profil, les Craft apps (et KDE Connect si l'utilisateur vient du Téléphone)
   - Marqueur `/etc/owos/configured` ; `sudo reboot` pour ouvrir la session graphique

### 🔍 Ce qu'il faut tester :

#### Interface :
- ☑️ Design flat avec palette noir/blanc/gris
- ☑️ Dock en bas de l'écran
- ☑️ Thème clair activé par défaut
- ☑️ Logo OwOs visible

#### Système :
```bash
# Ouvrir un terminal (Activités > Terminal)

# Vérifier l'identité OwOs
cat /etc/os-release
# Devrait afficher : NAME="OwOs"

# Tester neofetch
neofetch
# Logo OwOs avec infos système

# Vérifier les performances
htop

# Vérifier les groupes de l'utilisateur live
groups
# Doit contenir maintenance et helpdesk
```

#### Applications préinstallées :
- ☑️ Brave (navigateur par défaut, installé par `owos-apply`)
- ☑️ WordCraft (écriture de documents) et MailCraft (mails) — licence Craft ; **LibreOffice n'est pas installé**
- ☑️ Bureau choisi par le score (GNOME, XFCE, LXQt ou MATE) installé à la demande, avec le fond d'écran OwOs
- ☑️ Version affichée : `cat /etc/os-release` → `VERSION_ID="0.1.0"`

---

## 🪟 Tester le support Windows (optionnel)

```bash
# Dans la session Live, ouvrir un terminal

# Lancer le script d'installation
sudo install-windows-support.sh

# Choisir une option :
# 1) Wine uniquement
# 2) WinApps uniquement  
# 3) Les deux

# Tester Wine
wine --version
winecfg  # Ouvre la configuration
```

---

## 💾 Installation permanente (setup)

Si tu veux installer OwOs sur le disque :

1. **L'ISO démarre directement sur le debian-installer en mode texte** : le préseed préremplit français, clavier AZERTY, fuseau Europe/Paris, partitionnement guidé disque entier. Pas de session live, pas de bureau au démarrage.

2. **Aucun choix d'environnement pendant le setup** : seule la base Debian 13 est installée (outils OwOs copiés par le préseed). Le bureau final n'est pas demandé ici.

3. **Après l'installation (premier boot sur le disque)** :
   - Login `root` sur la console : `/etc/profile.d/owos-first-run.sh` lance l'assistant
   - Questionnaire whiptail **11 questions** (dont « Quel système utilises-tu aujourd'hui ? » : Windows / Mac / Linux / Téléphone / Aucun)
   - Le moteur de score sélectionne l'environnement selon le matériel et les réponses (un utilisateur qui vient du Téléphone : bonus GNOME + KDE Connect installé)
   - L'assistant télécharge et installe le bureau choisi, Brave, le profil de logiciels et les applications Craft ; `systemctl set-default graphical.target` est posé
   - Marqueur `/etc/owos/configured` : l'assistant ne se relance qu'après `sudo rm /etc/owos/configured`

4. **Redémarrage** : session graphique sur le bureau choisi, fond d'écran OwOs appliqué (`owos-wallpaper`).

5. **Relancer le questionnaire plus tard** : `sudo owos-questionnaire --gui` puis `sudo owos-apply --env <environnement> --profile <profil>`.

---

## ⚠️ Dépannage

### Le build échoue :

```bash
# Nettoyer complètement
cd /root/OwOs
rm -rf build
mkdir build

# Réessayer
bash scripts/build.sh
```

### Problèmes réseau pendant le build :

```bash
# Vérifier la connexion
ping -c 3 deb.debian.org

# Changer de miroir si nécessaire
nano build/config/archives/debian.list.chroot
```

### L'ISO ne boot pas :

- Vérifier que le BIOS/UEFI est correctement configuré
- Essayer en mode Legacy au lieu d'UEFI
- Vérifier l'intégrité de l'ISO : `md5sum build/live-image-*.iso`

### Proxmox LXC : permission denied :

```bash
# Activer les features nécessaires
pct set <ID> -features nesting=1,fuse=1
pct reboot <ID>
```

---

## 📊 Récapitulatif des commandes

```bash
# Installation complète en 6 commandes :
sudo apt update && sudo apt install -y git live-build debootstrap xorriso squashfs-tools
git clone https://github.com/sashou03/OwOs.git
cd OwOs
chmod +x scripts/build.sh
bash scripts/build.sh
ls -lh build/live-image-amd64.hybrid.iso
```

---

## 📚 Ressources supplémentaires

- 📖 [README.md](README.md) - Présentation générale
- 🪟 [WINDOWS-SUPPORT.md](WINDOWS-SUPPORT.md) - Guide Wine/WinApps
- 🐛 [Issues GitHub](https://github.com/sashou03/OwOs/issues) - Signaler un problème

---

## 🎉 Félicitations !

Tu as maintenant construit et testé OwOs ! N'hésite pas à :
- Personnaliser davantage le système
- Contribuer au projet
- Partager tes retours

---

*OwOs - Simple, rapide, élégant - Inspiré de macOS*
