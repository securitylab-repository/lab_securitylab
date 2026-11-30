#!/usr/bin/env python3
"""
Projet : exécution symbolique avec angr.

Objectif : trouver automatiquement, sans l'essayer soi-même, un mot de passe
accepté par bin/lab01-crackme/crackme0x00 (celui qui fait afficher
"Password OK :)" plutôt que "Invalid Password!").

Complétez les cases marquées TODO 1 à TODO 3. Lancez ensuite avec
`angr-python angr_template.py` (angr vit dans son propre environnement
Python, séparé de pwntools : voir README.md).
"""
import angr
import claripy

BINARY = "bin/lab01-crackme/crackme0x00"

proj = angr.Project(BINARY, auto_load_libs=False)

# TODO 1 : adresse de l'instruction qui affiche "Password OK :)" (le succès).
#          Indication : objdump -d -M intel bin/lab01-crackme/crackme0x00 puis
#          cherchez la chaîne avec `objdump -s -j .rodata ...`, et l'endroit
#          d'où elle est référencée (ou radare2 : `iz` puis `axt`).
FIND_ADDR = ...

# TODO 2 : adresse de l'instruction qui affiche "Invalid Password!" (l'échec).
#          Donner cette adresse à `avoid` permet à angr d'élaguer ce chemin
#          plutôt que de continuer à l'explorer inutilement.
AVOID_ADDR = ...

state = proj.factory.entry_state(
    # TODO 3 : le programme lit le mot de passe sur l'entrée standard (stdin).
    #          angr a besoin qu'on le lui dise explicitement pour le traiter
    #          comme une donnée symbolique (inconnue) plutôt que concrète.
    stdin=angr.SimFileStream(name='stdin', content=claripy.BVS('stdin', 8 * 64), has_end=False),
)

simgr = proj.factory.simulation_manager(state)
simgr.explore(find=FIND_ADDR, avoid=AVOID_ADDR)

if simgr.found:
    solution_state = simgr.found[0]
    password = solution_state.posix.dumps(0)  # ce qui a ete envoye sur stdin
    print("Mot de passe trouve :", password)
else:
    print("Aucun chemin trouve : verifiez FIND_ADDR/AVOID_ADDR (partie A).")
