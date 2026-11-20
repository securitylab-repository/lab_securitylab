#!/usr/bin/env bash
# Lance IDA sur le bureau noVNC (écran :1). Usage : bash ida/launch-ida.sh labs/01-radare2/bin/p1_arith.exe
IDA_DIR="${IDA_DIR:-$HOME/ida}"
if [ ! -x "$IDA_DIR/ida" ]; then
    echo "IDA n'est pas installé. Relance : bash ida/setup-ida.sh" >&2
    exit 1
fi
export DISPLAY="${DISPLAY:-:1}"
nohup "$IDA_DIR/ida" "$@" >/tmp/ida.log 2>&1 &
echo "IDA lancé. Ouvre le port 6080 (onglet Ports) pour voir le bureau."
