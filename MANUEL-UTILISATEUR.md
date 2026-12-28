# 🧑 Manuel utilisateur OwOs 0.1.0

Version **0.1.0** (visible avec `cat /etc/os-release`). L'ISO téléchargeable est la release `OwOs-0.1.0.iso` : https://github.com/sashou03/OwOs/releases/latest

## Démarrage

Le setup (installation sur le disque) se fait avec le **debian-installer en mode texte** : les réponses sont préremplies (français, clavier AZERTY, Europe/Paris, disque entier) et **l'environnement n'est pas demandé**. Seuls le mot de passe root et la création de l'utilisateur restent interactifs.

Au premier démarrage après l'installation, il n'y a pas de bureau : en se connectant en `root` sur la console, l'assistant se lance automatiquement (whiptail sur la console, Zenity si un bureau est déjà présent) :
1. diagnostic matériel (`info-pc`)
2. questionnaire (**11 questions**, une fenêtre par question — la 11ᵉ est « Quel système utilises-tu aujourd'hui ? » : Windows, Mac, Linux, Téléphone ou Aucun)
3. sélection de l'environnement par le moteur de score (recommandation en tête, alternatives proposées)
4. application : téléchargement et installation du bureau choisi, de Brave, du profil de logiciels et des applications Craft (WordCraft, MailCraft) ; **KDE Connect est installé si l'utilisateur vient du Téléphone**
5. `sudo reboot` : la session graphique s'ouvre sur le bureau choisi, avec le fond d'écran OwOs

L'assistant se relance à tout moment : `sudo rm /etc/owos/configured` puis `sudo owos-first-run`, ou menu « Assistant OwOs ». Le questionnaire seul : menu « Questionnaire OwOs ».

## Commandes simplifiées

| Tapez | Ce que ça fait |
|---|---|
| `uu` | Met à jour la liste des paquets et installe les mises à jour |
| `uu -s` | Simule la mise à jour : **rien n'est installé**, on voit seulement ce qui serait fait |
| `ii vlc gimp` | Installe des logiciels |
| `rr vlc` | Supprime des logiciels |
| `ss editeur video` | Cherche des logiciels |
| `nn` | Nettoyage : supprime les paquets devenus inutiles et vide le cache |
| `ncdu` | Analyse l'espace disque (navigation dans les dossiers) |

Pour les opérations qui modifient le système : `sudo uu -y`, `sudo ii <logiciel>`, `sudo rr <logiciel>`, `sudo nn`.

Le journal des opérations est dans `/var/log/owos.log`.

## Navigateur

Le navigateur est **Brave** (version client standard, sans fonctionnalités entreprise). Il vient du dépôt officiel de Brave, ajouté dans l'ISO, et il est défini comme navigateur par défaut : les mises à jour se font avec `sudo uu`.

## Écrire des documents et envoyer des mails (Craft apps)

WordCraft (traitement de texte) et MailCraft (messagerie) sont des applications open source installées depuis le dépôt Flatpak ArtCraft enregistré dans l'ISO :

```bash
sudo owos-apps --list   # applications disponibles
sudo owos-apps          # installe WordCraft, MailCraft et le launcher
```

Après installation, elles apparaissent dans le menu. MailCraft est aussi disponible en snap (`sudo snap install lunacd-mailcraft`). L'installation est journalisée dans `/var/log/owos.log`.

## Diagnostic matériel

```bash
info-pc            # version lisible
info-pc --json     # version JSON (utile pour l'automatisation)
```

## Choix de l'environnement

Le moteur de score exclut les environnements qui ne passent pas les seuils matériels (RAM, nombre de cœurs), puis classe les autres selon :
- l'usage déclaré (bureautique, web, développement, jeu, multimédia, administration)
- l'environnement familier (macOS, Windows, terminal)
- les besoins d'accessibilité (grands caractères, synthèse vocale)
- le système utilisé aujourd'hui (Windows, Mac, Linux, Téléphone, Aucun) : venir du Téléphone favorise un bureau avec intégration mobile (bonus GNOME + KDE Connect installé)
- le type de disque (SSD ou disque mécanique)

La recommandation est enregistrée dans `/var/lib/owos/recommendation.json`.

## Droits et sécurité

- Le compte root est verrouillé : toutes les interventions passent par `sudo`.
- Les groupes `maintenance` et `helpdesk` ont des droits **limités à des commandes précises** sans mot de passe :
  - `maintenance` : `uu`, `ii`, `rr`, `nn`, `owos-apply`
  - `helpdesk` : `info-pc`, `owos-questionnaire`, `owos-first-run`
- Les commandes `sudo` sont journalisées (syslog + `/var/log/sudo-io/`).

## Aide

- Ce manuel (`/usr/share/doc/owos/MANUEL-UTILISATEUR.md` dans l'ISO)
- Journal des commandes : `/var/log/owos.log`
- Support : canal déclaré dans le questionnaire (`glpi` ou email)
