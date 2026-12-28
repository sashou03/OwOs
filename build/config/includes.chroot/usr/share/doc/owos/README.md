# OwOs 0.1.0

<div align="center">
  <h3>🐾 Distribution Debian livrée en ISO prête à fonctionner 🐾</h3>
  <p><em>Version 0.1.0 - detection matériel, questionnaire, choix de l'environnement</em></p>
</div>

## 🎯 Objectif

OwOs est une distribution Linux basée sur **Debian stable (Bookworm)**, version **0.1.0**, optimisée pour offrir une expérience utilisateur fluide et moderne.

### ✨ Caractéristiques

- ⚡ **Optimisé pour les performances** (indexation désactivée, animations limitées)
- 💻 **Applications essentielles** : Brave, VLC, WordCraft, MailCraft
- 🔧 **Utilisateur final** : idéal pour usage quotidien (web, multimédia, bureautique)
- 🧩 **Détection matériel** : `info-pc` relevé CPU/RAM/GPU/disque enregistré en JSON
- 📋 **Questionnaire + moteur de score** : choix de l'environnement (GNOME, XFCE, LXQt, MATE) selon le matériel et les habitudes
- 🛠️ **Commandes simplifiées** : `uu` (mises à jour), `ii` (installer), `rr` (supprimer), `ss` (recherche), `nn` (nettoyage)
- 🔐 **Droits sudo encadrés** : root verrouillé, commandes précises sans mot de passe pour les groupes `maintenance` et `helpdesk`
- 🌐 **Brave** comme navigateur par défaut (dépôt officiel ajouté au build)
- 📝 **Licence Craft (ArtCraft)** : **WordCraft** pour l'écriture de documents et **MailCraft** pour les mails, installés via Flatpak (`sudo owos-apps`). Ce sont les applications bureautique d'OwOs : LibreOffice n'est pas installé.
- 📊 **ncdu** pour l'analyse d'espace disque

---

## 🛠️ Prérequis

### Pour construire l'ISO

Vous avez besoin d'une **machine Debian ou Ubuntu** avec :

```bash
apt update
apt install -y git live-build debootstrap squashfs-tools xorriso gnupg
```

### Pour tester

- **VM** : QEMU, VirtualBox, VMware
- **Clé USB** : 8 Go minimum
- **PC physique** : 2 Go RAM minimum (4 Go recommandé)

---

## 📍 Construction de l'ISO

### Étape 1 : Cloner le repo

```bash
git clone https://github.com/sashou03/OwOs.git
cd OwOs
```

### Étape 2 : Exécuter le script de build

```bash
chmod +x scripts/build.sh
./scripts/build.sh
```

Le script va :
1. Vérifier les dépendances
2. Configurer Live-Build
3. Générer l'ISO (10-30 min selon votre machine)

➡️ L'ISO finale sera dans : `build/live-image-amd64.hybrid.iso`

---

## 🖥️ Test de l'ISO

### Option 1 : QEMU (rapide)

```bash
qemu-system-x86_64 -cdrom build/live-image-amd64.hybrid.iso -m 2G -enable-kvm
```

### Option 2 : VirtualBox

1. Créer une nouvelle VM Linux (Debian 64-bit)
2. Allouer 2 Go RAM minimum
3. Attacher l'ISO comme disque optique
4. Démarrer

### Option 3 : Clé USB bootable

⚠️ **Attention** : cela effacera toutes les données sur la clé USB !

```bash
dd
```

Remplacez `/dev/sdX` par votre clé USB (vérifiez avec `lsblk`).

---

## 🛠️ Outils OwOs

### Diagnostic matériel

```bash
info-pc            # version lisible
info-pc --json     # écrit /var/lib/owos/hwinfo.json (cpu, cores, RAM, GPU, type de disque)
```

### Questionnaire et moteur de score

```bash
owos-questionnaire   # 10 questions (usage, habitudes, accessibilité)
owos-score           # exclut les environnements sous les seuils, score et classement
owos-apply           # installe l'environnement recommandé + le profil de logiciels
owos-first-run       # assistant de premier lancement (détection + questionnaire + application)
```

Le catalogue des environnements et ses seuils se règlent dans `build/config/includes.chroot/etc/owos/env-catalog.ini` (un environnement = 1 section : `min_ram_mib`, `min_cores`, poids de score). Les listes de logiciels par profil sont dans `etc/owos/profiles/` (bureautique, multimedia, jeu, developpement, admin-reseau).

### Commandes simplifiées

| Commande | Rôle | Exemple |
|---|---|---|
| `uu` | `apt update` + `apt upgrade` | `sudo uu -y` |
| `ii` | installation | `sudo ii vlc` |
| `rr` | suppression | `sudo rr vlc` |
| `ss` | recherche | `ss editeur video` |
| `nn` | nettoyage (`autoremove` + `clean`) | `sudo nn` |

Les commandes de modification écrivent dans `/var/log/owos.log`. `-s` sur `uu` simule sans rien installer.

### Droits sudo

Root est verrouillé dans l'ISO ; les interventions passent par `sudo`. `etc/sudoers.d/owos` donne `NOPASSWD` **uniquement** sur les commandes OwOs :

- groupe `maintenance` : `uu`, `ii`, `rr`, `nn`, `owos-apply`
- groupe `helpdesk` : `info-pc`, `owos-questionnaire`, `owos-first-run`

Validation obligatoire après modification : `sudo visudo -cf /etc/sudoers.d/owos`.

---

## 🌐 Brave et applications Craft

- **Brave** est le **navigateur par défaut** (Firefox n'est pas installé) : le dépôt officiel de Brave est ajouté par le hook `200-owos-brave.hook.chroot` (clé signée + ligne `sources.list.d`), le paquet `brave-browser` est installé au build, et Brave est défini comme navigateur par défaut (`update-alternatives` au build, `xdg-settings` au premier login). Les mises à jour de Brave arrivent avec `uu`. Version client standard : les fonctionnalités « entreprise » de Brave ne sont pas utilisées dans le projet.
- **Craft apps** (WordCraft pour l'écriture de documents, MailCraft pour les mails, open source) : la remote Flatpak ArtCraft est enregistrée au build par le hook `300-owos-craft.hook.chroot` (`/etc/flatpak/remotes.d`) et les applications sont **embarquées dans l'ISO** (installation système au build). Si une application n'a pas pu être installée pendant le build, elle se rattrape au premier lancement :

```bash
sudo owos-apps --list      # voir les applications disponibles
sudo owos-apps             # installe WordCraft, MailCraft et le launcher
```

`owos-apps` journalise dans `/var/log/owos.log` et est dans la liste NOPASSWD du groupe `maintenance`. MailCraft existe aussi en snap (`lunacd-mailcraft`) : la commande l'installe si snapd est présent.

---

## 🚀 ISO prête à fonctionner (livrable clé en main)

L'ISO est construite pour être donnée à un utilisateur final sans manipulation préalable :

1. **Démarrage** : session live en français, clavier AZERTY, fuseau Europe/Paris (`--bootappend-live "locales=fr_FR.UTF-8 keyboard-layouts=fr timezone=Europe/Paris"`).
2. **Setup = installation simple, sans choix d'environnement** : l'installateur (`debian-installer-launcher`, préseed français/clavier/disque guidé) installe le système de la session live. **L'utilisateur ne choisit pas le bureau pendant le setup.**
3. **Après le setup : questionnaire puis installation de l'environnement** : l'assistant `owos-first-run` se lance au premier login (autostart) — interface graphique Zenity (whiptail en console) : diagnostic matériel, 10 questions, sélection de l'environnement calculée par le score (alternative proposée), installation du bureau et du profil de logiciels, puis Craft apps. Marqueur `/etc/owos/configured` : il ne se relance pas à chaque boot.
4. **Utilisateur prêt** : `live-config` crée l'utilisateur avec les groupes `maintenance` et `helpdesk` (`etc/live/config.conf.d/10-user-setup.conf`) : `sudo uu`, `sudo ii`, `sudo owos-apps`... fonctionnent sans mot de passe.
5. **Applications livrées** : Brave (par défaut), VLC, WordCraft et MailCraft (licence Craft pour l'écriture et les mails — **pas de LibreOffice**), et les profils choisis par l'assistant.
6. **Relançable depuis le menu** : « Questionnaire OwOs » et « Assistant OwOs ».

---

## 📥 Télécharger l'ISO (version 0.1.0)

Les versions sont publiées comme **releases GitHub** avec l'ISO en pièce jointe :

- **OwOs 0.1.0** : https://github.com/sashou03/OwOs/releases/latest (fichier `OwOs-0.1.0.iso`)
- Nom de l'ISO produite par le build : `build/live-image-amd64.hybrid.iso` → renommée `OwOs-0.1.0.iso` pour la release
- Toutes les releases : https://github.com/sashou03/OwOs/releases
- Marqueur de version dans le système : `/etc/os-release` (`VERSION_ID="0.1.0"`) et `cat /etc/motd`

---

## 📚 Structure du projet

```
OwOs/
├── build/
│   └── config/
│       ├── hooks/
│       │   ├── 100-owos-permissions.hook.chroot   # chmod scripts, sudoers 0440, root verrouillé
│       │   ├── 200-owos-brave.hook.chroot         # dépôt Brave, installation, navigateur par défaut
│       │   └── 300-owos-craft.hook.chroot         # remote Flatpak + Craft apps embarquées
│       ├── package-lists/
│       │   └── owos-desktop.list.chroot         # Liste des paquets GNOME
│       ├── binary_debian-installer/
│       │   └── preseed.cfg                      # Préseed installeur (fr, clavier, disque guidé)
│       └── includes.chroot/
│           ├── etc/
│           │   ├── live/config.conf.d/10-user-setup.conf  # Groupes de l'utilisateur live
│           │   ├── owos/env-catalog.ini         # Catalogue + seuils des environnements
│           │   ├── owos/profiles/*.list         # Listes de logiciels par profil
│           │   ├── sudoers.d/owos               # Droits sudo par profil
│           │   ├── xdg/autostart/owos-first-run.desktop
│           │   └── skel/.config/owos-setup.sh   # Config thème + dock
│           └── usr/local/bin/
│               ├── info-pc                      # Detection materiel -> JSON
│               ├── owos-questionnaire           # Questionnaire 10 questions
│               ├── owos-score                   # Moteur de score
│               ├── owos-apply                   # Installation environnement + profil
│               ├── owos-first-run               # Assistant premier lancement
│               ├── owos-apps                    # Installation Craft apps (Flatpak)
│               └── uu ii rr ss nn               # Commandes simplifiees
├── scripts/
│   ├── build.sh                     # Script de build automatique
│   ├── install-windows-support.sh   # Installation Wine / WinApps
│   └── wine.reg
└── README.md
```

---

## 🆘 FAQ

### Comment personnaliser les paquets installés ?

Éditez `build/config/package-lists/owos-desktop.list.chroot` et ajoutez/retirez des paquets.

### Comment changer le thème ou le dock ?

Éditez `build/config/includes.chroot/etc/skel/.config/owos-setup.sh`.

### Ça ne marche pas !

Vérifiez que :
- Vous êtes sur Debian/Ubuntu
- `live-build` est installé
- Vous êtes connecté en root
- Vous avez assez d'espace disque (5 Go minimum)

---

## 🤝 Contribution

Les contributions sont les bienvenues ! N'hésitez pas à :
- Ouvrir une issue
- Proposer une pull request
- Partager vos idées

---

## 📜 Licence

OwOs est sous licence MIT. Utilisez-le librement !

---

<div align="center">
  <p>Fait avec ❤️ par <a href="https://github.com/sashou03">sashou03</a></p>
</div>
