#!/bin/bash
# make-release.sh - Fabrique l'ISO 0.1.0 et publie la release GitHub avec l'ISO
# À lancer sur une machine Debian (live-build + gh installés), depuis la racine du repo.
set -euo pipefail

VERSION="0.1.0"
REPO="sashou03/OwOs"
ISO_NAME="OwOs-${VERSION}.iso"

if [ "$(id -u)" != "0" ]; then
    echo "Lancez en root : sudo scripts/make-release.sh" >&2
    exit 1
fi

# 1. Build de l'ISO
./scripts/build.sh

if [ ! -f build/live-image-amd64.hybrid.iso ]; then
    echo "Build échoué : pas d'ISO dans build/live-image-amd64.hybrid.iso" >&2
    exit 1
fi

# 2. ISO nommée pour la release + empreinte
cp -f build/live-image-amd64.hybrid.iso "$ISO_NAME"
sha256sum "$ISO_NAME" > "${ISO_NAME}.sha256"
ls -lh "$ISO_NAME" "${ISO_NAME}.sha256"

# 3. Tag + release GitHub (gh installé et authentifié : gh auth login)
git tag -a "v${VERSION}" -m "OwOs ${VERSION}" || true
git push origin "v${VERSION}" || true

if command -v gh >/dev/null 2>&1; then
    if gh release view "v${VERSION}" --repo "$REPO" >/dev/null 2>&1; then
        gh release upload "v${VERSION}" "$ISO_NAME" "${ISO_NAME}.sha256" --repo "$REPO" --clobber
    else
        gh release create "v${VERSION}" "$ISO_NAME" "${ISO_NAME}.sha256" \
            --repo "$REPO" \
            --title "OwOs ${VERSION}" \
            --notes "OwOs ${VERSION} : ISO live préconfigurée (assistant de premier lancement, Brave navigateur par défaut, WordCraft/MailCraft, commandes simplifiées, installeur inclus, session en français)."
    fi
    echo "Release publiée : https://github.com/${REPO}/releases/tag/v${VERSION}"
elif [ -n "${GITHUB_TOKEN:-}" ]; then
    # Pas de gh : upload des pièces jointes via l'API GitHub (token avec Contents: Read and write)
    ./scripts/attach-iso-release.sh "$ISO_NAME"
else
    echo "gh absent et GITHUB_TOKEN non défini : publie la release à la main sur https://github.com/${REPO}/releases/new (tag v${VERSION}, joindre ${ISO_NAME})"
fi
