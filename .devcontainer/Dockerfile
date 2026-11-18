# Labs TP1 (chapitre 1, « lire et rétro-analyser ») et TP heap overflow
# (chapitre 2, « corruption mémoire »). IDA n'est PAS inclus : chaque
# étudiant l'installe avec sa propre licence.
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

RUN python3 -m venv /opt/pwn \
    && /opt/pwn/bin/pip install --no-cache-dir pwntools \
    && ln -s /opt/pwn/bin/python3 /usr/local/bin/pwpython

RUN curl -fsSL -o /root/.gdbinit-gef.py \
        https://raw.githubusercontent.com/hugsy/gef/master/gef.py \
    && echo "source /root/.gdbinit-gef.py" > /root/.gdbinit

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

# Sources des programmes du TP1 et guide
COPY src/ /opt/lab-src/
COPY TP1-radare2.md /opt/lab-src/

# Compilation des binaires PE du TP1, avec les mêmes options que le cours
RUN mkdir -p /home/etudiant/lab \
    && cd /opt/lab-src \
    && for f in p1_arith p2_cond p3_loop p4_buffer p5_mystere; do \
         x86_64-w64-mingw32-gcc -O0 -g -fno-stack-protector -o /home/etudiant/lab/$f.exe $f.c; \
       done \
    && cp /opt/lab-src/TP1-radare2.md /home/etudiant/lab/ \
    && cd /home/etudiant/lab && sha256sum *.exe > SHA256SUMS

# Binaire ELF et bibliothèque du TP heap overflow (fourni déjà compilé, glibc 2.36)
COPY heap/bin/ /home/etudiant/lab-heap/
COPY heap/src/ /home/etudiant/lab-heap/src/
RUN chmod +x /home/etudiant/lab-heap/app \
    && cd /home/etudiant/lab-heap && sha256sum app libc.so.6 > SHA256SUMS \
    && chown -R etudiant:etudiant /home/etudiant

USER etudiant
WORKDIR /home/etudiant/lab
CMD ["/bin/bash", "-l"]
