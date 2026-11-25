# Security Lab : TP de rétro-analyse et d'exploitation mémoire

Ce dépôt regroupe plusieurs TP indépendants, tous dans le même Codespace :

| # | Dossier | Sujet | Chapitre |
|---|---|---|---|
| 1 | [`labs/01-radare2/`](labs/01-radare2) | Lire et rétro-analyser un binaire (radare2 / IDA) | 1 |
| 2 | [`labs/02-heap-overflow/`](labs/02-heap-overflow) | Débordement de tampon sur le tas | 2 |
| 3 | [`labs/03-heap-arb-free/`](labs/03-heap-arb-free) | UAF, tcache poisoning, FSOP (House of Apple 2) | 2 |
| 4 | [`labs/04-uaf-game/`](labs/04-uaf-game) | Use-after-free : réutilisation de chunk | 2 |
| 5 | [`labs/05-buffer-overflow-basic/`](labs/05-buffer-overflow-basic) | Débordement de pile basique, 32 bits (sans puis avec injection de shellcode) | 2 |
| 6 | [`labs/06-rop-ret2libc/`](labs/06-rop-ret2libc) | Contourner NX : ret-to-libc et ROP chains, 32 bits | 2 |

D'autres labs pourront s'ajouter au même endroit, numérotés à la suite
(`labs/07-.../`, etc.) : voir [Ajouter un nouveau lab](#ajouter-un-nouveau-lab)
en fin de fichier.

## Démarrer

1. Clique sur **Code**, puis **Codespaces**, puis **Create codespace on main**.
2. Attends la fin de la construction (quelques minutes la première fois).
3. Chaque lab a son propre dossier sous `labs/`, avec son sujet (`subject.md`
   ou `subject.pdf`) et les fichiers fournis (`bin/`, `src/`, `libs/`).
4. Des aide-mémoires sur les outils utilisés (Pwntools, etc.) sont dans
   [`outils/`](outils).

## Lab 1 : radare2 (chapitre 1)

```
cd labs/01-radare2/bin
sha256sum -c SHA256SUMS
r2 -A p1_arith.exe
```

Les binaires sont des exécutables Windows (PE, x86-64), compilés à la
construction de l'image à partir de `labs/01-radare2/src/` (ils ne sont donc
pas suivis par git : `.gitignore` exclut `labs/01-radare2/bin/`). Tu peux les
analyser, pas les lancer. Sujet : `labs/01-radare2/subject.md` (ou
`subject.pdf`). Réponds dans `rendu/01-radare2/partie-a.md` à `partie-d.md`.

## Lab 2 : débordement de tas (chapitre 2)

```
cd labs/02-heap-overflow
sha256sum -c SHA256SUMS
cd bin
./app
```

`app` est un ELF Linux x86-64 (glibc 2.36) : il s'exécute directement dans le
Codespace, pas besoin de patch. Sujet : `labs/02-heap-overflow/subject.pdf`.
Réponds dans `rendu/02-heap-overflow/partie-a.md` à `partie-c.md`.

Outils disponibles : `gdb` avec le greffon **GEF** déjà chargé (`heap
chunks`, `vmmap`, etc.), `pwntools` via `pwpython` (environnement Python
séparé, pour ne pas interférer avec le Python système, aide-mémoire dans
[`outils/pwntools.md`](outils/pwntools.md)), et `checksec`
(`checksec file ./app` : canari, NX, PIE, RELRO, ASLR).

`labs/02-heap-overflow/bin/exploit.py` est fourni avec un squelette à
compléter (trois cases `TODO 1` à `TODO 3`, chacune marquée `...`) : la
partie C du sujet guide son remplissage. Une fois complété, lance-le avec
`pwpython exploit.py`, depuis `labs/02-heap-overflow/bin/`.

## Lab 3 : heap arbitraire, tcache poisoning, FSOP (chapitre 2)

```
cd labs/03-heap-arb-free
sha256sum -c SHA256SUMS
cd bin
./heap_arb_free
```

`heap_arb_free` est lié (rpath + éditeur de liens dynamique) à la
`bin/libs/libc.so.6` fournie à côté : il s'exécute tel quel, en local, sans
service réseau. **Important :** l'éditeur de liens dynamique et le rpath sont
des chemins *relatifs* (`./libs/...`), résolus par rapport au répertoire
courant au lancement, pas par rapport à l'emplacement du binaire — il faut
donc être dans `bin/` (là où se trouve aussi `libs/`) pour lancer
`./heap_arb_free`, pas dans `labs/03-heap-arb-free/` directement. Sujet :
`labs/03-heap-arb-free/subject.pdf`. Réponds dans
`rendu/03-heap-arb-free/partie-a.md` à `partie-g.md`.

Même environnement `gdb`/`gef`/`pwntools` que pour le lab 2. Écris et lance
ton exploit avec `pwpython exploit.py`, depuis `labs/03-heap-arb-free/bin/`.

## Lab 4 : use-after-free (chapitre 2)

```
cd labs/04-uaf-game/bin
sha256sum -c SHA256SUMS
./uaf_game
```

`uaf_game` est un ELF Linux x86-64, compilé à la construction de l'image à
partir de `labs/04-uaf-game/src/` (comme le lab 1, il n'est donc pas suivi
par git : `.gitignore` exclut `labs/04-uaf-game/bin/`). Il s'exécute
directement, sans libc particulière ni rpath. Sujet : `labs/04-uaf-game/subject.pdf`.
Réponds dans `rendu/04-uaf-game/partie-a.md` à `partie-d.md`.

Même environnement `gdb`/`gef`/`pwntools` que pour les labs 2 et 3. Comme
pour le lab 2 (mais contrairement au lab 3), `labs/04-uaf-game/bin/exploit.py`
est fourni avec un squelette à compléter (cinq cases `TODO 1` à `TODO 5`,
chacune marquée `...`) : les parties C et D du sujet guident son
remplissage. Une fois complété, lance-le avec `pwpython exploit.py`, depuis
`labs/04-uaf-game/bin/`.

## Lab 5 : débordement de pile basique, 32 bits (chapitre 2)

```
cd labs/05-buffer-overflow-basic
sha256sum -c SHA256SUMS
cd bin
./crackme0x00
```

`crackme0x00` est un ELF **32 bits** (i386), le seul du dépôt : contrairement
aux autres labs (x86-64 natifs), il a besoin de la libc i386 installée dans
l'image (`dpkg --add-architecture i386` + `libc6:i386` dans le `Dockerfile`)
pour s'exécuter sur ce Codespace amd64. Il est déjà compilé et suivi par git,
comme les labs 2 et 3 (pas de recompilation à l'image). Sujet :
`labs/05-buffer-overflow-basic/subject.pdf`. Réponds dans
`rendu/05-buffer-overflow-basic/partie-a.md` et `partie-b.md`.

Partie A : détourner `EIP` à la main (sans injecter de code), en sautant
directement vers des fonctions déjà présentes dans le binaire
(`win_password`, `reveal_flag`). Partie B : automatiser avec `pwntools` et
injecter un shellcode (`shellcraft.sh()`) exécuté depuis la pile — NX/DEP est
désactivé pour ce lab (`-Wl,-z,execstack`), le chapitre sur les protections
mémoire explique pourquoi cette technique échouerait sinon.

Même environnement `gdb`/`pwntools` que les autres labs (`gdb` natif de
l'image débogue directement un process i386 sur cet hôte amd64, sans paquet
supplémentaire). `labs/05-buffer-overflow-basic/bin/exploit.py` est fourni
avec un squelette à compléter (trois cases `TODO 1` à `TODO 3`) : la partie B
du sujet guide son remplissage. Une fois complété, lance-le avec `pwpython
exploit.py`, depuis `labs/05-buffer-overflow-basic/bin/`.

## Lab 6 : ret-to-libc et ROP chains, 32 bits (chapitre 2)

```
cd labs/06-rop-ret2libc
sha256sum -c SHA256SUMS
cd bin
./target
```

`target` est un ELF **32 bits** (i386), comme le lab 5 (même support i386
dans l'image). Contrairement au lab 5, **NX est actif** sur ce binaire : pas
de shellcode injecté possible, le sujet détourne le flux d'exécution en
réutilisant du code déjà présent (`ret-to-libc`), puis en enchaînant
plusieurs appels par programmation orientée retour (`ROP`), jusqu'à lire
`flag.txt` via une suite `open`/`read`/`write`. Binaire déjà compilé et suivi
par git (origine : tutoriels CS6265, Georgia Tech — voir
`labs/06-rop-ret2libc/` pour le détail des adaptations par rapport à
l'original, qui tournait sur une VM dédiée). Sujet :
`labs/06-rop-ret2libc/subject.pdf`. Réponds dans
`rendu/06-rop-ret2libc/partie-a.md` et `partie-b.md`.

Outil supplémentaire par rapport aux autres labs : `ropper` (recherche de
gadgets `pop`/`ret`), installé dans le même environnement que `pwntools`.
`labs/06-rop-ret2libc/bin/exploit.py` est fourni avec un squelette à
compléter (huit cases `TODO 1` à `TODO 8`) : les parties A et B du sujet
guident son remplissage. Une fois complété, lance-le avec `pwpython
exploit.py`, depuis `labs/06-rop-ret2libc/bin/`.

## Installer et lancer IDA (pour le TP IDA, lab 1)

IDA n'est pas fourni dans le dépôt. Tu l'installes toi-même, avec ta propre licence. Il s'affiche dans le navigateur grâce à un bureau noVNC.

### 1. Télécharger l'installateur sur ton PC

Télécharge l'installateur **Linux x64** (fichier `.run`) ici :

https://1drv.ms/u/c/fa32c12364b59ea9/IQAxjlze9y4jS7rDyFSq5u70Ab0YrD_yd5NbCoLY8-qs4DY?e=YjWeeF

Ouvre le lien dans ton navigateur. Ne prends pas la version Windows ou macOS : le Codespace est un Linux x64, même si ton PC est différent.

### 2. Déposer l'installateur dans le Codespace

Dans l'explorateur de VS Code (panneau de gauche), glisse le fichier `.run` dans le dossier `ida/`.

### 3. Ajouter ta licence

Choisis une des deux méthodes :

- **Secret GitHub (recommandé).** Sur GitHub : **Settings, Codespaces, New secret**. Nom : `IDA_LICENSE`. Valeur : le contenu de ton fichier `.hexlic`. Associe le secret à ton dépôt du TP. Reconstruis ensuite le Codespace (palette de commandes `Ctrl+Maj+P`, puis « Codespaces: Rebuild Container »).
- **Fichier.** Glisse ton fichier `.hexlic` dans `ida/license/`. Il n'est pas envoyé sur GitHub.

Si l'installateur demande un mot de passe, crée de la même façon un secret `IDA_INSTALL_PASSWORD`.

### 4. Lancer l'installation

```
bash ida/setup-ida.sh
```

L'installation prend quelques minutes. Le message `[ida] ...` indique chaque étape. IDA est installé dans `~/ida`, et ta licence dans `~/.idapro/`.

### 5. Ouvrir IDA

```
bash ida/launch-ida.sh labs/01-radare2/bin/p1_arith.exe
```

Ouvre l'onglet **Ports** de VS Code. Clique sur l'icône de navigateur à côté du port **6080** (« Bureau (noVNC) »). Le mot de passe du bureau est `noPassword`. IDA apparaît dans la fenêtre.

### En cas de problème

- Rien n'apparaît : regarde `/tmp/ida.log`.
- « IDA n'est pas installé » : relance `bash ida/setup-ida.sh` et lis les messages.
- Licence refusée : vérifie que le secret contient bien tout le fichier `.hexlic`.

## Rendre

```
git add rendu
git commit -m "Rendu labs 1 a 3"
git push
```

Le dernier `push` avant la date limite fait foi.

## Ajouter un nouveau lab

1. Crée `labs/NN-slug/` (numéro suivant, nom court en minuscules) avec :
   - `subject.md` ou `subject.pdf` (l'énoncé)
   - `src/` (sources fournies, si pertinent)
   - `bin/` et/ou `libs/` (binaires déjà compilés, à suivre directement par
     git — sauf s'ils doivent être recompilés à l'image, comme le lab 1 : dans
     ce cas, ajoute le dossier à `.gitignore`)
2. Crée `rendu/NN-slug/` avec un `partie-X.md` par partie du sujet.
3. Si le lab a des binaires déjà suivis par git (cas le plus courant) :
   ajoute une ligne `verify_bundled_lab NN-slug` (et le `chmod +x` qui va
   avec) dans `.devcontainer/postCreate.sh`. Si ses binaires doivent être
   compilés à l'image (comme le lab 1), ajoute un bloc `COPY`/`RUN` dédié dans
   `.devcontainer/Dockerfile`, sur le modèle du lab 01.
4. Ajoute une section au tableau et au corps de ce `README.md`.
5. Reconstruis le Codespace (« Codespaces: Rebuild Container ») pour que les
   changements du `Dockerfile` prennent effet ; un simple `git pull` suffit
   pour un lab à binaires déjà suivis par git (pas de rebuild nécessaire).

Les mises à jour de ce dépôt (nouveaux labs, correctifs) peuvent se faire
aussi bien depuis ce dépôt source que directement dans un Codespace ouvert
sur `origin` : dans les deux cas, un simple `git push` suffit à les
propager.
