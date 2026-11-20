# IDA dans le Codespace

IDA est installé au démarrage du Codespace, avec la licence de l'étudiant. Il s'affiche dans le navigateur grâce à noVNC.

## Fournir l'installateur

Un des deux choix :
- déposer le fichier `*.run` dans ce dossier `ida/`
- ou définir le secret Codespaces `IDA_INSTALLER_URL` (lien de téléchargement)

Si l'installateur demande un mot de passe, définir le secret `IDA_INSTALL_PASSWORD`.

## Fournir la licence

Chaque étudiant utilise sa propre licence. Un des deux choix :
- secret Codespaces `IDA_LICENSE` : coller le contenu du fichier `.hexlic`
  (GitHub, Settings, Codespaces, Secrets, New secret)
- ou déposer son fichier dans `ida/license/` (ce dossier est ignoré par git)

Après avoir ajouté un secret, reconstruis le Codespace (palette de commandes : « Codespaces: Rebuild Container »), ou lance `bash ida/setup-ida.sh`.

## Lancer IDA

```
bash ida/launch-ida.sh labs/01-radare2/bin/p1_arith.exe
```

Puis ouvre l'onglet **Ports** de VS Code, clique sur le port **6080** (« Bureau (noVNC) ») pour afficher le bureau dans le navigateur. Le mot de passe du bureau est `noPassword`.

## En cas de problème

- Journal de l'installation : sortie du terminal de création du Codespace.
- Journal d'IDA : `/tmp/ida.log`.
