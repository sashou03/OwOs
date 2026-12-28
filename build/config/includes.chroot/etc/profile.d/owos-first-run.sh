#!/bin/sh
# OwOs : lance l'assistant au premier login sur la console (install mode texte).
# Apres l'installation par le debian-installer, il n'y a pas d'environnement :
# le questionnaire (whiptail) tourne sur la console, puis owos-apply installe
# l'environnement demande par le moteur de score.
if [ -f /etc/owos/configured ]; then
    exit 0
fi
if [ "$(id -u)" = "0" ] && [ -t 1 ] && [ -x /usr/local/bin/owos-first-run ]; then
    /usr/local/bin/owos-first-run
fi
