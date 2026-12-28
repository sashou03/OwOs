# Fond d'écran OwOs

Le fond d'écran est fourni par le logo OwOs. L'image est installée dans le système :

```
/usr/local/share/backgrounds/owos-wallpaper.png
```

Dans le dépôt, déposez le fichier ici :
`build/config/includes.chroot/usr/local/share/backgrounds/owos-wallpaper.png`

## Tailles à générer (PNG, ratio 16:9)

| Usage | Taille | Fichier |
|---|---|---|
| Standard (Full HD, la plupart des écrans) | **1920 x 1080** | `owos-wallpaper.png` |
| Écran 2K / QHD | **2560 x 1440** | `owos-wallpaper-2k.png` |
| Écran 4K | **3840 x 2160** | `owos-wallpaper-4k.png` |

Recommandations :
- Format **PNG**, compressé (moins de 1 Mo pour 1920x1080).
- Fond sombre en bas, logo OwOs centré sur la zone haute : les icônes du dock
  et les noms d'icônes se lisent mieux sur un fond dégradé.
- Variante sombre utile pour GNOME (mode sombre) : mêmes tailles, logo en clair.
- Ne pas mettre de texte dans la partie basse de l'image (dock en bas).

## Ce qui installe le fond d'écran

- `usr/local/bin/owos-wallpaper` : applique l'image au lanceur de session
  (GNOME via gsettings, XFCE via xfconf, LXQt via pcmanfm-qt).
- `etc/xdg/autostart/owos-wallpaper.desktop` : exécuté à chaque login.
- `etc/skel/.config/owos-setup.sh` : fond d'écran GNOME au premier login.

Si l'image est absente, les environnements gardent leur fond par défaut.
