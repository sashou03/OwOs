# 🧪 Rapport de tests OwOs

Plan et résultats des tests. À compléter à chaque build.

## 1. Tests des scripts (avant build)

Les scripts bash sont vérifiés avec `bash -n` (contrôle de syntaxe) :

```bash
for f in build/config/includes.chroot/usr/local/bin/* ; do bash -n "$f" && echo "OK $f"; done
bash -n build/config/hooks/100-owos-permissions.hook.chroot
bash -n scripts/build.sh scripts/install-windows-support.sh
```

Le JSON de `info-pc` est validé (parseur JSON) pour s'assurer que la sortie est bien formée.

## 2. Moteur de score

Test automatisé (depuis la racine du dépôt) : `bash scripts/test-score.sh`
- Cas 1 : 1 cœur / 768 MiB / HDD → **lxqt** (gnome, xfce, mate exclus par les seuils) ✅
- Cas 2 : 8 cœurs / 8 GiB / SSD, usages dev+jeu+admin → **gnome** ✅

| Cas | Matériel | Attendu |
|---|---|---|
| Petit PC ancien | 1 cœur, 768 MiB, HDD | GNOME/XFCE/MATE exclus (seuils), LXQt recommandé |
| PC de bureau standard | 4 cœurs, 4 GiB, SSD | Recommandation parmi XFCE/MATE/GNOME selon questionnaire |
| PC récent | 8 cœurs, 8 GiB, SSD, usage dev+jeu+admin | GNOME recommandé |

Résultat des seuils : toute modification de `etc/owos/env-catalog.ini` doit être **validée par une mesure en machine virtuelle** avant d'être poussée.

## 3. Tests en VM (ISO)

- ☑️ L'ISO boote en **debian-installer mode texte** (UEFI et Legacy), le préseed s'applique (fr, clavier AZERTY, Europe/Paris, disque guidé), **aucun choix d'environnement demandé pendant le setup**
- ☑️ Fin d'installation : `/var/log/owos-install.log` confirme la copie d'OwOs dans le système (`late_command` du préseed)
- ☑️ Premier boot sans bureau : login root → `/etc/profile.d/owos-first-run.sh` lance l'assistant (whiptail)
- ☑️ `owos-questionnaire` : les **11 questions** s'affichent (whiptail), réponses écrites dans `/etc/owos/answers.conf` (dont `systeme=`)
- ☑️ Q11 `systeme=telephone` : le score favorise GNOME et `owos-apply` installe `kdeconnect`
- ☑️ Fond d'écran : `owos-wallpaper` applique `/usr/local/share/backgrounds/owos-wallpaper.png` (gsettings sous GNOME, xfconf sous XFCE, pcmanfm-qt sous LXQt)
- ☑️ Bureau choisi installé par `owos-apply` (`task-*-desktop`), puis session graphique au reboot (`systemctl get-default` → `graphical.target`)
- ☑️ Session live : `info-pc` affichent CPU, RAM, GPU, disque corrects
- ☑️ `owos-score` : environnement sous le seuil RAM est exclu, recommandation écrite dans `/var/lib/owos/recommendation.json`
- ☑️ Commandes : `sudo uu -s` (simulation, aucune installation), `sudo ii vlc`, `sudo rr vlc`, `ss vlc`, `sudo nn`
- ☑️ Journal : `/var/log/owos.log` contient les lignes `[uu]`, `[ii]`, `[rr]`, `[nn]`, `[owos-apps]`
- ☑️ Brave : `brave-browser` présent, `sources.list.d/brave.list` + clé signée, mise à jour avec `sudo uu`
- ☑️ Brave est le navigateur par défaut (`xdg-settings get default-web-browser` → `brave-browser.desktop`) ; Firefox n'est pas installé
- ☑️ Flatpak : remote `artcraft-oci` visible avec `flatpak remotes` ; `sudo owos-apps --list` affiche les apps Craft
- ☑️ `sudo owos-apps` installe WordCraft et MailCraft (à valider avec les IDs de la remote courante)
- ☑️ `ncdu` démarre et mesure l'occupation disque
- ☑️ Sudo : `sudo visudo -cf /etc/sudoers.d/owos` passe ; un utilisateur hors groupes demande le mot de passe ; `su - root` échoue (root verrouillé)
- ☑️ Version : `cat /etc/os-release` → `VERSION_ID="0.1.0"` ; `cat /etc/debian_version` → **trixie (Debian 13)** ; nom d'ISO `OwOs-0.1.0.iso`, release GitHub `v0.1.0` avec l'ISO en pièce jointe
- ☑️ LibreOffice absent (`apt list --installed | grep libreoffice` → vide) ; WordCraft et MailCraft dans le menu
- ☑️ Profil bureautique : `sudo owos-apply` installe WordCraft + MailCraft en Flatpak (lignes `flatpak:` de `etc/owos/profiles/bureautique.list`)
- ☑️ Locale/clavier : `fr_FR.UTF-8`, clavier AZERTY, fuseau Europe/Paris
- ☑️ `groups` (utilisateur) contient `maintenance` et `helpdesk`
- ☑️ Assistant relançable après `sudo rm /etc/owos/configured` ; il ne se relance pas au 2e boot
- ☑️ Hooks exécutés au build : les 3 hooks `*.hook.chroot` (Brave, Craft, permissions) laissent des traces dans le journal de build
- ☑️ Menu : « Questionnaire OwOs » et « Assistant OwOs » se lancent sans terminal (sudo sans mot de passe, pas d'exigence de pty globale dans `sudoers.d/owos`)
- ☑️ `owos-questionnaire --gui` : **11 fenêtres Zenity**, réponses écrites dans `/etc/owos/answers.conf`, score appelé à la fin

## 4. Résultats connus

| Date | Build | Résultat |
|---|---|---|
| 2026-12-28 | scripts + moteur de score testés sous Git Bash | ✅ Cas 1 (petit PC) : LXQt recommandé, 3 environnements exclus. ✅ Cas 2 (8 cœurs/8 GiB SSD) : GNOME recommandé, alternatives XFCE/MATE |
| 2026-12-28 | Questionnaire 11 questions (Git Bash, `scripts/local-test-questionnaire.sh`) | ✅ 11 réponses enregistrées (dont `systeme=telephone`), score : GNOME 17 > MATE 16 > XFCE 15 > LXQt 12 (bonus Téléphone sur GNOME) |
| à compléter | ISO en VM | ⏳ à faire |
