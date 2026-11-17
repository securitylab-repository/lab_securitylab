#!/usr/bin/env bash
# Installe IDA dans ~/ida et place la licence de l'étudiant.
# Lancé automatiquement par le devcontainer (postCreateCommand).
# Ne bloque jamais le Codespace : en cas de problème, il affiche un message.
#
# Entrées possibles :
#   Installateur : un fichier ida/*.run dans le dépôt,
#                  ou le secret Codespaces IDA_INSTALLER_URL (lien de téléchargement).
#   Mot de passe : secret Codespaces IDA_INSTALL_PASSWORD (si l'installateur en demande un).
#   Licence      : secret Codespaces IDA_LICENSE (contenu du fichier .hexlic),
#                  ou un fichier ida/license/*.hexlic déposé par l'étudiant.

HERE="$(cd "$(dirname "$0")" && pwd)"
IDA_DIR="${IDA_DIR:-$HOME/ida}"

say() { echo "[ida] $*"; }

if [ -x "$IDA_DIR/ida" ]; then
    say "IDA est déjà installé dans $IDA_DIR."
else
    INSTALLER="$(ls "$HERE"/*.run 2>/dev/null | head -n 1)"
    if [ -z "$INSTALLER" ] && [ -n "${IDA_INSTALLER_URL:-}" ]; then
        say "Téléchargement de l'installateur."
        INSTALLER="/tmp/ida-installer.run"
        curl -fsSL -A "Mozilla/5.0" -o "$INSTALLER" "$IDA_INSTALLER_URL" || { say "Échec du téléchargement (lien refusé ?)."; INSTALLER=""; }
        if [ -n "$INSTALLER" ] && head -c 512 "$INSTALLER" | grep -qi "<html"; then
            say "Le lien renvoie une page web, pas l'installateur (lien de partage non direct)."
            INSTALLER=""
        fi
    fi
    if [ -z "$INSTALLER" ]; then
        say "Aucun installateur trouvé (ida/*.run ou secret IDA_INSTALLER_URL). IDA non installé."
        exit 0
    fi
    chmod +x "$INSTALLER"
    say "Installation dans $IDA_DIR (quelques minutes)."
    ARGS=(--mode unattended --prefix "$IDA_DIR")
    [ -n "${IDA_INSTALL_PASSWORD:-}" ] && ARGS+=(--installpassword "$IDA_INSTALL_PASSWORD")
    "$INSTALLER" "${ARGS[@]}" || { say "Échec de l'installation."; exit 0; }
fi

# Licence de l'étudiant
mkdir -p "$HOME/.idapro"
if [ -n "${IDA_LICENSE:-}" ]; then
    printf '%s' "$IDA_LICENSE" > "$HOME/.idapro/idapro.hexlic"
    say "Licence écrite depuis le secret IDA_LICENSE."
elif ls "$HERE"/license/*.hexlic >/dev/null 2>&1; then
    cp "$HERE"/license/*.hexlic "$HOME/.idapro/"
    say "Licence copiée depuis ida/license/."
else
    say "Pas de licence trouvée. Ajoute le secret IDA_LICENSE ou un fichier ida/license/*.hexlic."
fi
exit 0
