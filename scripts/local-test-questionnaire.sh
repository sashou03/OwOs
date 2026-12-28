#!/bin/bash
# Test local du questionnaire (11 questions) + moteur de score, sans root.
# A lancer depuis Git Bash : bash scripts/local-test-questionnaire.sh
set -e
base=/c/Users/Sasha/Documents/Strata/Workspace/OwOs
BIN="$base/build/config/includes.chroot/usr/local/bin"
CATALOG="$base/build/config/includes.chroot/etc/owos/env-catalog.ini"
export PATH="$BIN:$PATH"
mkdir -p /tmp/owos
echo '{"ram_mib": 8192, "cpu_cores": 8, "disk_type": "ssd"}' > /tmp/owos/hw.json

# Copie du questionnaire ecrite dans /tmp, avec le score pointe sur les fichiers locaux
sed -e 's#ANSWERS="/etc/owos/answers.conf"#ANSWERS="/tmp/owos/answers.conf"#' \
    -e 's#^owos-score --answers#owos-score --hw /tmp/owos/hw.json --catalog '"$CATALOG"' --answers#' \
    "$BIN/owos-questionnaire" > /tmp/owos/q

printf "%s\n" bureautique windows oui oui non non none mensuel debutant glpi telephone | bash /tmp/owos/q
echo "----- answers -----"
cat /tmp/owos/answers.conf
