# Rice Palenight : accent par thème

**But :** un bureau cohérent et moins monochrome, sans repartir de zéro.
**Hors périmètre :** les touches des raccourcis, les fonds d'écran, eww/polybar/i3/hypr.

**Approche retenue :** étendre la config quickshell existante. Écarté : repartir
d'une config toute faite (perd les 25 thèmes), couleurs extraites du fond d'écran
(résultat imprévisible, dépendance en plus).

## Décisions
- `accent:` dans chaque `themes/*/colors.txt`, repli sur `fg` s'il manque.
- `ColorLoader.alpha(nom, opacité)` pour les variantes translucides.
- `Panels.qml` + `quickshell ipc call panels toggle <dmenu|theme-switcher|powermenu>`
  remplacent `boolean.js` et son interrogation 4 fois par seconde. Un seul panneau à la fois.
- `set-theme.js` ne remplace que les clés de couleur de VS Code ; un `settings.json`
  illisible n'est jamais écrasé.
- Un changement de thème rapide finit toujours sur le dernier thème choisi.

## Vérification
- `node --test quickshell/script/set-theme.test.js`
- Capture de la barre et des trois panneaux, journal quickshell sans erreur.
