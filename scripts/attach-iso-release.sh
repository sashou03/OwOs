#!/bin/bash
# OwOs 0.1.0 - attache l'ISO (et son empreinte sha256) à la release GitHub v0.1.0
# Nécessite un token GitHub avec la permission "Contents: Read and write".
# Usage :
#   GITHUB_TOKEN=ghp_xxx ./scripts/attach-iso-release.sh [chemin/vers/OwOs-0.1.0.iso]
set -euo pipefail

REPO="sashou03/OwOs"
TAG="v0.1.0"
NAME="OwOs 0.1.0"
ISO="${1:-OwOs-0.1.0.iso}"
API="https://api.github.com"

[ -n "${GITHUB_TOKEN:-}" ] || { echo "GITHUB_TOKEN requis (permission Contents: Read and write)"; exit 1; }
[ -f "$ISO" ] || { echo "ISO introuvable : $ISO - construis d'abord ./scripts/build.sh"; exit 1; }

AUTH="Authorization: Bearer $GITHUB_TOKEN"

# 1. S'assurer que la release existe
REL_JSON=$(curl -s -H "$AUTH" "$API/repos/$REPO/releases/tags/$TAG")
REL_ID=$(printf '%s' "$REL_JSON" | grep -o '"id": *[0-9]*' | head -1 | grep -o '[0-9]*')

if [ -z "$REL_ID" ]; then
    echo "Création de la release $TAG..."
    REL_JSON=$(curl -s -X POST -H "$AUTH" -H "Content-Type: application/json" \
        -d "{\"tag_name\":\"$TAG\",\"name\":\"$NAME\",\"prerelease\":true,\"draft\":false,\"target_commitish\":\"owos\"}" \
        "$API/repos/$REPO/releases")
    REL_ID=$(printf '%s' "$REL_JSON" | grep -o '"id": *[0-9]*' | head -1 | grep -o '[0-9]*')
    [ -n "$REL_ID" ] || { echo "Echec création release : $REL_JSON"; exit 1; }
fi
echo "Release : id=$REL_ID"

# 2. Empreinte sha256
sha256sum "$ISO" > "$ISO.sha256"

# 3. Upload des pièces jointes (upload_url est fourni par la release, hors API normale)
# L'upload_url fournie par GitHub contient un gabarit : .../assets{?name,label}
# Il faut retirer le gabarit ENTIER (le "sed 's/{?name}//'" laisse ",label}" -> HTTP 400).
UPLOAD_URL=$(printf '%s' "$REL_JSON" | sed -n 's/.*"upload_url": *"\([^"]*\)".*/\1/p' | sed 's/{[^}]*}//')
[ -n "$UPLOAD_URL" ] || { echo "upload_url introuvable - token sans accès ?"; exit 1; }

for f in "$ISO" "$ISO.sha256"; do
    name=$(basename "$f")
    echo "Upload de $name..."
    resp=$(curl -s -w "\n%{http_code}" -X POST \
        -H "$AUTH" -H "Content-Type: application/octet-stream" \
        --data-binary "@$f" "$UPLOAD_URL?name=$name")
    code=$(printf '%s' "$resp" | tail -n 1)
    body=$(printf '%s' "$resp" | sed '$d')
    if [ "$code" = "201" ] || [ "$code" = "200" ]; then
        echo "  OK ($code)"
    else
        echo "  Echec (HTTP $code) : $body"
    fi
done

echo "Release : https://github.com/$REPO/releases/tag/$TAG"
