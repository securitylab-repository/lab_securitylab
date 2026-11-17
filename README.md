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

## Installer et lancer IDA (pour le TP IDA)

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
bash ida/launch-ida.sh lab/p1_arith.exe
```

Ouvre l'onglet **Ports** de VS Code. Clique sur l'icône de navigateur à côté du port **6080** (« Bureau (noVNC) »). Le mot de passe du bureau est `noPassword`. IDA apparaît dans la fenêtre.

### En cas de problème

- Rien n'apparaît : regarde `/tmp/ida.log`.
- « IDA n'est pas installé » : relance `bash ida/setup-ida.sh` et lis les messages.
- Licence refusée : vérifie que le secret contient bien tout le fichier `.hexlic`.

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
