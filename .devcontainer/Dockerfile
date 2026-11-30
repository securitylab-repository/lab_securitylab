# Labs du chapitre 1 (« lire et rétro-analyser »), du chapitre 2
# (« corruption mémoire ») et du projet (fuzzing, exécution symbolique).
# Chaque lab vit dans labs/NN-slug/ à la racine du dépôt (sujet,
# binaires/sources fournis) ; les réponses vont dans rendu/NN-slug/ (sauf le
# projet, rendu séparément). IDA n'est PAS inclus : chaque étudiant l'installe
# avec sa propre licence (voir ida/README.md).
#
# Pour ajouter un nouveau lab NN-slug, voir "Ajouter un nouveau lab" dans
# README.md : le cas général (binaires suivis par git) ne touche pas à ce
# Dockerfile, seul un lab à binaires compilés à l'image (comme le 01) a
# besoin d'un bloc COPY + RUN dédié ici.
FROM debian:trixie-slim

ENV DEBIAN_FRONTEND=noninteractive

# Compilateur croisé MinGW (binaires PE, comme dans le chapitre 1) et outils de base
RUN apt-get update && apt-get install -y --no-install-recommends \
        gcc-mingw-w64-x86-64 binutils file xxd less nano ca-certificates curl \
        sudo procps iproute2 \
    && rm -rf /var/lib/apt/lists/*

# gdb (+ GEF) et pwntools pour le TP heap overflow (binaire ELF x86-64)
RUN apt-get update && apt-get install -y --no-install-recommends \
        gdb gdbserver python3 python3-pip python3-venv build-essential \
    && rm -rf /var/lib/apt/lists/*

# `pwpython` est un script qui exec() l'interpréteur du venv par son chemin
# réel : un simple lien symbolique (ln -s .../python3 /usr/local/bin/pwpython)
# fait parfois échouer la détection du venv par Python (pyvenv.cfg non
# trouvé selon la façon dont l'exécutable symlinké est résolu), ce qui se
# traduit par `ModuleNotFoundError: No module named 'pwn'` alors que le venv
# est pourtant correctement installé.
# ropper (lab 06, recherche de gadgets pop/ret) installe dans le meme venv.
RUN python3 -m venv /opt/pwn \
    && /opt/pwn/bin/pip install --no-cache-dir pwntools ropper \
    && printf '#!/bin/sh\nexec /opt/pwn/bin/python3 "$@"\n' > /usr/local/bin/pwpython \
    && printf '#!/bin/sh\nexec /opt/pwn/bin/ropper "$@"\n' > /usr/local/bin/ropper \
    && chmod +x /usr/local/bin/pwpython /usr/local/bin/ropper

RUN curl -fsSL -o /root/.gdbinit-gef.py \
        https://raw.githubusercontent.com/hugsy/gef/master/gef.py \
    && echo "source /root/.gdbinit-gef.py" > /root/.gdbinit

# seccomp-tools (gem Ruby) : dump/analyse de filtres seccomp (seccomp-tools
# dump/disasm), utile pour un futur lab orienté sandboxing. libseccomp-dev
# fournit à la fois la bibliothèque et ses en-têtes, nécessaires à la
# compilation de l'extension native du gem.
# DESACTIVE TEMPORAIREMENT : build en echec a verifier (gem install ou
# paquet apt indisponible sur debian:trixie-slim) avant de reactiver, et
# remettre la mention dans README.md.
#RUN apt-get update && apt-get install -y --no-install-recommends \
#        ruby ruby-dev libseccomp-dev \
#    && rm -rf /var/lib/apt/lists/* \
#    && gem install --no-document seccomp-tools

# checksec (slimm609/checksec, reecriture Go du checksec.sh historique) :
# protections d'un binaire (canari, NX, PIE, RELRO, ASLR...). Different de
# pwntools (qui a sa propre commande `checksec` interne) : celui-ci reste
# disponible meme sans activer le venv /opt/pwn. Paquet .deb officiel, avec
# verification de l'empreinte comme pour radare2 ci-dessous.
ARG CHECKSEC_DEB_SHA256=00895423951ca6539f3cb65838201f4c4d766c0bff1a6467e08650a4862b4878
RUN curl -fsSL -o /tmp/checksec.deb \
        https://github.com/slimm609/checksec/releases/download/3.2.0/checksec_3.2.0_amd64.deb \
    && echo "${CHECKSEC_DEB_SHA256}  /tmp/checksec.deb" | sha256sum -c - \
    && apt-get update \
    && apt-get install -y --no-install-recommends /tmp/checksec.deb \
    && rm -rf /var/lib/apt/lists/* /tmp/checksec.deb

# radare2 6.2.4, depuis la release officielle GitHub, avec vérification de l'empreinte
ARG R2_DEB_SHA256=7019eedc0e0e87d1f53d6b8f5fc62b898567679c5efdce7fbfc557c9e7655e90
RUN curl -fsSL -o /tmp/radare2.deb \
        https://github.com/radareorg/radare2/releases/download/6.2.4/radare2_6.2.4_amd64.deb \
    && echo "${R2_DEB_SHA256}  /tmp/radare2.deb" | sha256sum -c - \
    && apt-get update \
    && apt-get install -y --no-install-recommends /tmp/radare2.deb \
    && rm -rf /var/lib/apt/lists/* /tmp/radare2.deb

# Bibliothèques demandées par l'interface Qt d'IDA (l'installation d'IDA se fait
# au démarrage du Codespace, voir ida/setup-ida.sh : rien d'IDA dans l'image)
RUN apt-get update && apt-get install -y --no-install-recommends \
        libgl1 libdbus-1-3 libfontconfig1 libglib2.0-0t64 libsecret-1-0 \
        libxkbcommon-x11-0 libxcb-cursor0 libxcb-icccm4 libxcb-image0 \
        libxcb-keysyms1 libxcb-randr0 libxcb-render-util0 libxcb-shape0 \
        libxcb-shm0 libxcb-sync1 libxcb-xfixes0 libxcb-xinerama0 libxcb-xkb1 \
        libpython3.13 libopengl0 libglx0 libegl1 libxkbcommon0 libxi6 \
        libxrender1 libxcomposite1 libxdamage1 libxrandr2 libxtst6 libxcb-glx0 \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m -s /bin/bash etudiant \
    && echo "etudiant ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/etudiant \
    && chmod 0440 /etc/sudoers.d/etudiant \
    && cp /root/.gdbinit-gef.py /home/etudiant/.gdbinit-gef.py \
    && echo "source /home/etudiant/.gdbinit-gef.py" > /home/etudiant/.gdbinit

# --- Lab 01 : radare2 (chapitre 1) ------------------------------------------
# Sources des programmes et sujet ; compilation des binaires PE avec les
# mêmes options que le cours.
COPY labs/01-radare2/src/ /opt/lab-src/01-radare2/
COPY labs/01-radare2/subject.md /opt/lab-src/01-radare2/

RUN mkdir -p /home/etudiant/labs/01-radare2 \
    && cd /opt/lab-src/01-radare2 \
    && for f in p1_arith p2_cond p3_loop p4_buffer p5_mystere; do \
         x86_64-w64-mingw32-gcc -O0 -g -fno-stack-protector -o /home/etudiant/labs/01-radare2/$f.exe $f.c; \
       done \
    && cp /opt/lab-src/01-radare2/subject.md /home/etudiant/labs/01-radare2/ \
    && cd /home/etudiant/labs/01-radare2 && sha256sum *.exe > SHA256SUMS

# --- Lab 04 : use-after-free (chapitre 2) -----------------------------------
# Contrairement aux labs 02/03, ce binaire n'a besoin d'aucune libc
# particulière ni d'offset figé : on le compile donc à l'image, avec le gcc
# et la glibc de cette image (debian:trixie-slim), comme pour le lab 01.
# -g est volontaire ici (contrairement au lab 02) : le sujet demande d'afficher
# `print *player` sous gdb, qui a besoin du type de la structure player_t.
COPY labs/04-uaf-game/src/ /opt/lab-src/04-uaf-game/

RUN mkdir -p /home/etudiant/labs/04-uaf-game \
    && gcc -g -fPIE -fstack-protector-all -D_FORTIFY_SOURCE=2 -Wl,-z,now -Wl,-z,relro \
         -o /home/etudiant/labs/04-uaf-game/uaf_game /opt/lab-src/04-uaf-game/uaf_game.c \
    && echo "FLAG{uaf_tcache_reuse_demo}" > /home/etudiant/labs/04-uaf-game/flag.txt \
    && cd /home/etudiant/labs/04-uaf-game && sha256sum uaf_game > SHA256SUMS

# --- Labs 05, 06 : premiers labs en 32 bits (i386) --------------------------
# Contrairement aux autres (x86-64 natif), labs/05-buffer-overflow-basic/bin/
# crackme0x00 et labs/06-rop-ret2libc/bin/target ont besoin de la libc et de
# l'editeur de liens dynamique i386 pour s'executer. L'image reste amd64
# (debian:trixie-slim sur un Codespace, qui tourne en amd64) : il suffit
# d'ajouter l'architecture i386 en secondaire (multiarch), pas besoin d'un
# cross-compilateur ni de qemu (les deux binaires sont deja compiles, suivis
# par git comme pour les labs 02/03 ci-dessous). gdb natif debogue un process
# i386 sans paquet supplementaire sur un hote amd64.
RUN dpkg --add-architecture i386 \
    && apt-get update && apt-get install -y --no-install-recommends \
        libc6:i386 \
    && rm -rf /var/lib/apt/lists/*

# --- Labs 02, 03, 05, 06, 07 (et suivants) : binaires ELF pré-compilés -----
# Contrairement au lab 01 (PE, compilé à l'image), les binaires Linux de ces
# labs sont déjà suivis par git dans labs/NN-slug/{bin,libs}/ : ils arrivent
# directement avec le clone du dépôt dans l'espace de travail du Codespace
# (voir postCreateCommand dans devcontainer.json pour le chmod +x et la
# vérification SHA256SUMS), rien à construire ni à copier dans l'image ici.

# --- Lab 07 (projet) : AFL++ (fuzzing) --------------------------------------
# Paquet Debian officiel (confirmé disponible sur trixie/amd64) : fournit
# afl-fuzz, afl-cc, afl-showmap, etc., pour un usage quotidien simple.
RUN apt-get update && apt-get install -y --no-install-recommends afl++ \
    && rm -rf /var/lib/apt/lists/*

# Le paquet Debian ne fournit PAS afl-qemu-trace (binaire de trace du mode
# QEMU, nécessaire pour fuzzer un binaire précompilé sans ses sources, cas de
# labs/07-projet-fuzzing-angr/bin/fuzzing/gif2png) : on le compile depuis les
# sources officielles. qemu_mode/build_qemu_support.sh exige deux fichiers
# précis dans le même arbre source, à la racine du dépôt cloné (verifie
# verbatim dans ce script) :
#   [ ! -f "../config.h" ]      -> deja present apres le git clone (statique)
#   [ ! -f "../afl-showmap" ]   -> PAS present apres un simple clone, doit
#                                  etre compile ; message du script si
#                                  absent : "compile AFL first!"
# D'ou le `make afl-showmap` ci-dessous avant le script QEMU : l'etape
# manquante dans la premiere version de ce bloc (qui ne faisait qu'un
# `apt-get install afl++` a cote, sans jamais construire CE depot source),
# et qui expliquait l'echec silencieux (afl-qemu-trace absent apres coup).
# `make afl-showmap` cible precisement ce seul binaire (pas afl-fuzz/afl-cc,
# deja fournis par le paquet Debian ci-dessus, ni le mode LLVM, qui a besoin
# de clang/llvm-dev non installes ici) : plus rapide, moins de risque
# d'echec que les cibles agregees `all`/`source-only` du Makefile.
# Ce bloc reste volontairement non bloquant (`|| ...`) : si la compilation
# échoue malgré tout (réseau, changement en amont...), l'image continue de
# se construire avec afl-fuzz seul (mode non instrumenté en repli).
# Voir labs/07-projet-fuzzing-angr/README.md pour le détail.
RUN ( apt-get update \
      && apt-get install -y --no-install-recommends \
           build-essential ca-certificates git pkg-config \
           python3 python3-dev python3-setuptools \
           automake flex bison libtool libglib2.0-dev libpixman-1-dev \
           meson ninja-build \
      && git clone --depth 1 https://github.com/AFLplusplus/AFLplusplus /opt/AFLplusplus \
      && cd /opt/AFLplusplus \
      && make afl-showmap \
      && cd qemu_mode \
      && CPU_TARGET=x86_64 ./build_qemu_support.sh \
      && find /opt/AFLplusplus -maxdepth 1 -name 'afl-qemu-trace' -exec install -m 0755 {} /usr/local/bin/ \; \
      && test -x /usr/local/bin/afl-qemu-trace \
      && rm -rf /opt/AFLplusplus /var/lib/apt/lists/* \
    ) || ( rm -rf /opt/AFLplusplus /var/lib/apt/lists/* \
           && echo "[Dockerfile] AVERTISSEMENT : build du mode QEMU d'AFL++ en echec, afl-fuzz reste disponible sans ce mode (voir labs/07-projet-fuzzing-angr/README.md)" )

# --- Lab 07 (projet) : angr (execution symbolique) --------------------------
# Environnement Python separe (comme /opt/pwn) : angr a ses propres
# contraintes de version, a ne pas melanger avec pwntools/ropper.
RUN python3 -m venv /opt/angr \
    && /opt/angr/bin/pip install --no-cache-dir angr \
    && printf '#!/bin/sh\nexec /opt/angr/bin/python3 "$@"\n' > /usr/local/bin/angr-python \
    && chmod +x /usr/local/bin/angr-python

RUN chown -R etudiant:etudiant /home/etudiant

USER etudiant
WORKDIR /home/etudiant
CMD ["/bin/bash", "-l"]
