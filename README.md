# TP1 : lire et rétro-analyser avec radare2

## Démarrer

1. Clique sur **Code**, puis **Codespaces**, puis **Create codespace on main**.
2. Attends la fin de la construction (quelques minutes la première fois).
3. Dans le terminal :

```
cd lab
r2 -A p1_arith.exe
```

Les binaires sont des exécutables Windows. Tu peux les analyser, pas les lancer.

## Travail à faire

Le sujet est dans `TP1-radare2.pdf` (version Markdown : `TP1-radare2.md`). Réponds dans les fichiers du dossier `rendu/` :

- `partie-a.md`, `partie-b.md`, `partie-c.md`, `partie-d.md`

## Rendre

```
git add rendu
git commit -m "Rendu TP1"
git push
```

Le dernier `push` avant la date limite fait foi.
