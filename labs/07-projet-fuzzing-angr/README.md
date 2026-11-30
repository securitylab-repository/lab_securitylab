# Lab 7 (projet) : fuzzing et exécution symbolique — notes pour l'enseignant

Ce lab correspond à `cours_avl/projet_26_27/sujet.tex` (hors dépôt), aux
deux parties qui se prêtent à un Codespace (« Fuzzing » et « Exécution
symbolique »). La partie protections/ASLR du même sujet reste sur la VM du
cours (adresses non reproductibles sans un environnement dédié).

**Bug corrigé dans la source** : `sujet.tex` contenait un `\end{questions}`
surnuméraire juste avant `\end{document}` (aucun `\begin{questions}`
correspondant), qui empêchait toute compilation. Corrigé dans la source,
avant de produire `subject.pdf`.

## Origine des fichiers

- `bin/fuzzing/gif2png` et `bin/fuzzing/input/sample.gif` : téléchargés
  depuis l'URL donnée par le sujet lui-même
  (`github.com/securitylab-repository/scripts/.../fuzzing_projet.zip`),
  puis committés ici pour ne pas dépendre de la disponibilité future de ce
  lien. `gif2png` est un vrai utilitaire (conversion GIF → PNG), ELF 64 bits
  **lié statiquement**, non strippé (debug_info présent) — aucune dépendance
  particulière, s'exécute nativement sur l'image amd64 du Codespace.
- `bin/lab01-crackme/crackme0x00` et `bin/lab03-stackovfl/crackme0x00` :
  binaires originaux des tutoriels **CS6265** (Georgia Tech), déjà présents
  dans ce vault (`Overleaf/TPS_AVL/PROJET_AVL_2022_2023/cs6265/tuts/`),
  copiés tels quels (pas de recompilation). ELF 32 bits : fonctionnent grâce
  au support i386 déjà ajouté au `Dockerfile` pour les labs 5/6.

## Point non vérifié : le mode QEMU d'AFL++

Le sujet demande de fuzzer `gif2png` avec AFL, **sans fournir son code
source** : il s'agit donc de fuzzing « boîte noire » (binaire non
recompilé avec l'instrumentation AFL habituelle), qui a normalement besoin
du **mode QEMU** d'AFL++ pour instrumenter les branches à l'exécution.

Le paquet Debian `afl++` (confirmé disponible sur trixie/amd64, voir
`packages.debian.org/trixie/afl++`) fournit `afl-fuzz`, `afl-cc`, etc.,
mais **pas** `afl-qemu-trace` (absent de la liste des fichiers du paquet).
Le `Dockerfile` tente donc de le compiler depuis les sources officielles
(`AFLplusplus/qemu_mode/build_qemu_support.sh`), dans un bloc `RUN` rendu
non bloquant (`|| echo ...`) : si cette compilation échoue, le reste de
l'image se construit quand même, juste sans `afl-qemu-trace`.

**Premier essai (poussé, puis testé par l'utilisateur) : échec.**
`which afl-qemu-trace` n'affichait rien une fois le Codespace construit.
Cause identifiée a posteriori, en lisant le script verbatim : il exige deux
fichiers précis à la racine du dépôt cloné, avant même de commencer —
`../config.h` (présent tel quel après un simple `git clone`, c'est un
fichier statique du dépôt) et `../afl-showmap` (absent après un simple
clone : c'est un binaire que seul `make` produit). Le premier bloc ne
faisait qu'un `apt-get install afl++` à côté, sans jamais compiler CE dépôt
source : `build_qemu_support.sh` s'arrêtait donc immédiatement sur
`[-] Error: ../afl-showmap not found - compile AFL first!`, un échec
silencieux pour qui ne lit pas le journal de build (capturé par le `|| ...`
englobant). Corrigé en ajoutant `make afl-showmap` avant le script QEMU
(ce seul binaire, pas les cibles agrégées `all`/`source-only` qui tirent
aussi le mode LLVM, non installé ici).

**Ce deuxième essai n'est pas non plus vérifié par une vraie construction**
(toujours pas d'environnement amd64/Docker fonctionnel disponible ici) : il
repose sur une lecture verbatim du script officiel (sanity-check et chemins
exacts), pas sur un `docker build` réussi. À reconfirmer après un nouveau
rebuild :

```
which afl-qemu-trace   # present si le build a reussi
```

Si encore absent, **repli documenté dans le README principal** : fuzzing
non instrumenté (`afl-fuzz` sans `-Q`), plus lent mais fonctionnel —
`gif2png` a des bugs de parsing historiques réels, probablement atteignables
même sans guidage de couverture sur la durée d'un projet. Si le besoin s'en
fait sentir, une alternative plus robuste serait de packager un binaire
`afl-qemu-trace` précompilé séparément (non fait ici) ou de documenter une
compilation manuelle par l'étudiant à l'intérieur du Codespace déjà lancé.

## Angr

Testé uniquement pour la cohérence du squelette (`angr_template.py`) avec
l'API `angr` (noms de fonctions, signature de `SimFileStream`) : je n'ai pas
exécuté ce script jusqu'au bout (pas trouvé moi-même les adresses
`FIND_ADDR`/`AVOID_ADDR` pour `crackme0x00`, laissées en `TODO` à dessein).
`angr` est installé dans son propre environnement virtuel (`/opt/angr`,
commande `angr-python`), séparé de `/opt/pwn`, par précaution : les deux
projets ont des contraintes de version Python/dépendances différentes et
pourraient entrer en conflit dans un même venv.
