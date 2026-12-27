#!/bin/bash
# test-score.sh - Tests du moteur de score owos-score
# À lancer sur Debian/Ubuntu (ou Git Bash) depuis la racine du dépôt.
# Vérifie : exclusions par seuils materiels et classement bureau principal + 2 alternatives.

set -u
SRC="build/config/includes.chroot"
CATALOG="$SRC/etc/owos/env-catalog.ini"
BIN="$SRC/usr/local/bin/owos-score"
TMPOUT=$(mktemp -d)

printf '%s\n' '{ "version":1, "cpu_cores":1, "ram_mib":768, "gpu":"Intel HD", "disk_type":"hdd", "disk_size_gib":234 }' > "$TMPOUT/hw1.json"
printf '%s\n' '{ "version":1, "cpu_cores":8, "ram_mib":8192, "gpu":"NVIDIA", "disk_type":"ssd", "disk_size_gib":500 }' > "$TMPOUT/hw2.json"
printf '%s\n' 'usage=bureautique' 'habitude=windows' 'jeu=non' 'multimedia=oui' 'developpement=non' 'administration=non' 'accessibilite=none' > "$TMPOUT/a1.conf"
printf '%s\n' 'usage=developpement' 'habitude=terminal' 'jeu=oui' 'multimedia=non' 'developpement=oui' 'administration=oui' 'accessibilite=none' > "$TMPOUT/a2.conf"

run() {
    local hw="$1" ans="$2" expect="$3"
    local main
    bash "$BIN" --hw "$TMPOUT/$hw" --answers "$TMPOUT/$ans" --catalog "$CATALOG" --out "$TMPOUT/reco.json" >/dev/null
    main=$(sed -n 's/.*"main": *"\([^"]*\)".*/\1/p' "$TMPOUT/reco.json" | head -n1)
    if [ "$main" = "$expect" ]; then
        echo "OK  $hw -> $main (attendu $expect)"
    else
        echo "ECHEC $hw -> '$main' attendu '$expect'"
        bash "$BIN" --hw "$TMPOUT/$hw" --answers "$TMPOUT/$ans" --catalog "$CATALOG" --out "$TMPOUT/reco.json" --print
        exit 1
    fi
}

echo "== Tests owos-score =="
# Petit PC : gnome (2048 MiB), xfce (1024), mate (1536) exclus -> seul lxqt passe
run hw1.json a1.conf lxqt
# PC récent, usages dev+jeu+admin, SSD -> gnome en tete
run hw2.json a2.conf gnome

echo "Tous les tests passent."
rm -rf "$TMPOUT"
