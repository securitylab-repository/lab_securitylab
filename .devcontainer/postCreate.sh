#!/bin/bash
# Lancé une fois après la création du Codespace (voir devcontainer.json,
# postCreateCommand). Pour ajouter un nouveau lab NN-slug avec des binaires
# déjà suivis par git (comme 02, 03), ajoute juste une ligne
# verify_bundled_lab ci-dessous. Pour un lab dont les binaires sont compilés
# à l'image (comme 01), copie-les depuis /home/etudiant/labs/NN-slug/.
set -uo pipefail
cd "$(dirname "$0")/.."

# --- Lab 01 : radare2 (binaires PE compilés dans l'image, pas suivis par git) ---
mkdir -p labs/01-radare2/bin
cp -n /home/etudiant/labs/01-radare2/*.exe labs/01-radare2/bin/ 2>/dev/null
cp -n /home/etudiant/labs/01-radare2/SHA256SUMS labs/01-radare2/bin/ 2>/dev/null
(cd labs/01-radare2/bin && sha256sum -c SHA256SUMS)

# --- Lab 04 : use-after-free (binaire compile dans l'image, pas suivi par git) ---
mkdir -p labs/04-uaf-game/bin
cp -n /home/etudiant/labs/04-uaf-game/uaf_game labs/04-uaf-game/bin/ 2>/dev/null
cp -n /home/etudiant/labs/04-uaf-game/flag.txt labs/04-uaf-game/bin/ 2>/dev/null
cp -n /home/etudiant/labs/04-uaf-game/SHA256SUMS labs/04-uaf-game/bin/ 2>/dev/null
chmod +x labs/04-uaf-game/bin/uaf_game 2>/dev/null
(cd labs/04-uaf-game/bin && sha256sum -c SHA256SUMS)
# Squelette a completer (parties C/D du sujet) : -n pour ne jamais ecraser les
# modifications de l'etudiant lors d'un rebuild/pull ulterieur.
cp -n labs/04-uaf-game/exploit_template.py labs/04-uaf-game/bin/exploit.py 2>/dev/null

# --- Labs à binaires déjà suivis par git (02, 03, ...) --------------------
verify_bundled_lab() {
    local lab="$1"
    if [ -f "labs/$lab/SHA256SUMS" ]; then
        (cd "labs/$lab" && sha256sum -c SHA256SUMS) \
            || echo "[postCreate] ATTENTION : empreinte invalide pour labs/$lab" >&2
    fi
}

chmod +x labs/02-heap-overflow/bin/app 2>/dev/null
verify_bundled_lab 02-heap-overflow
# Squelette a completer (partie C du sujet) : -n pour ne jamais ecraser les
# modifications de l'etudiant lors d'un rebuild/pull ulterieur.
cp -n labs/02-heap-overflow/exploit_template.py labs/02-heap-overflow/bin/exploit.py 2>/dev/null

chmod +x labs/03-heap-arb-free/bin/heap_arb_free 2>/dev/null
# L'editeur de liens dynamique bundle est execve() directement par le noyau
# (PT_INTERP) : il a besoin du bit executable, pas seulement libc.so.6 (mappee
# en lecture par le linker, qui ne l'exige pas).
chmod +x labs/03-heap-arb-free/bin/libs/ld-linux-x86-64.so.2 2>/dev/null
verify_bundled_lab 03-heap-arb-free

chmod +x labs/05-buffer-overflow-basic/bin/crackme0x00 2>/dev/null
verify_bundled_lab 05-buffer-overflow-basic
# Squelette a completer (partie B du sujet) : -n pour ne jamais ecraser les
# modifications de l'etudiant lors d'un rebuild/pull ulterieur.
cp -n labs/05-buffer-overflow-basic/exploit_template.py labs/05-buffer-overflow-basic/bin/exploit.py 2>/dev/null

chmod +x labs/06-rop-ret2libc/bin/target 2>/dev/null
verify_bundled_lab 06-rop-ret2libc
# Squelette a completer (parties A/B du sujet) : -n pour ne jamais ecraser les
# modifications de l'etudiant lors d'un rebuild/pull ulterieur.
cp -n labs/06-rop-ret2libc/exploit_template.py labs/06-rop-ret2libc/bin/exploit.py 2>/dev/null

chmod +x labs/07-projet-fuzzing-angr/bin/fuzzing/gif2png 2>/dev/null
chmod +x labs/07-projet-fuzzing-angr/bin/lab01-crackme/crackme0x00 2>/dev/null
chmod +x labs/07-projet-fuzzing-angr/bin/lab03-stackovfl/crackme0x00 2>/dev/null
verify_bundled_lab 07-projet-fuzzing-angr
# Squelette angr a completer : -n pour ne jamais ecraser les modifications de
# l'etudiant lors d'un rebuild/pull ulterieur.
cp -n labs/07-projet-fuzzing-angr/angr_template.py labs/07-projet-fuzzing-angr/angr_exploit.py 2>/dev/null

# Ajouter ici, pour chaque nouveau lab à binaires suivis par git :
#   chmod +x labs/NN-slug/bin/<binaire> 2>/dev/null
#   verify_bundled_lab NN-slug

bash ida/setup-ida.sh
