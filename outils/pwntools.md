# Pwntools : aide-mémoire

> Source : Root-Me PRO, ressource « Pwntools » (<https://root-me.pro/resources/019d955e-6333-7046-a829-6c10d17027c9>). Reproduit ici pour un usage hors-ligne pendant les labs.

## Description

Pwntools est un framework Python visant à faciliter l'exploitation de
binaires à plusieurs niveaux : communication avec le programme, manipulation
de processus locaux ou distants, construction d'exploits, parsing de
données, etc.

Dans ce dépôt, `pwntools` est déjà installé dans un environnement Python
séparé (`/opt/pwn`) pour ne pas interférer avec le Python système : on
lance les scripts avec `pwpython`, pas `python3`.

## Prérequis

Avant d'utiliser Pwntools, il est conseillé d'avoir des bases en :

- programmation Python,
- Linux,
- notions de base en exploitation binaire.

## Installation (hors de ce dépôt)

```bash
$ pip install pwntools
```

## Utilisation

En incluant la librairie Pwntools, on dispose de plusieurs fonctions pour
communiquer avec des programmes.

```python
from pwn import *
```

## Configuration du contexte

Plusieurs paramètres de Pwntools peuvent être configurés à l'aide de la
variable globale `context`.

```python
context.arch = "amd64"
context.os = "linux"
context.bits = 64
context.endian = "little"
context.log_level = "debug"
```

Il est cependant préférable de spécifier `context.binary` : Pwntools peut
alors définir le reste des variables automatiquement.

```python
context.binary = ELF("./vuln")
```

## Communication

La fonction `process` permet de lancer un processus. L'objet retourné
permet ensuite d'interagir avec le programme lancé. Il est aussi possible
de se connecter à un service distant avec `remote`, ou en SSH.

```python
# programme local
context.binary = exe = ELF("./vuln")
io = process([exe.path])

# service distant
io = remote(HOST, PORT)

# ssh
s = ssh(host=HOST, user=USER, password=PASS, port=PORT)
io = s.process("./vuln")
```

Plusieurs fonctions permettent de recevoir des données du processus :

```python
leak = io.recvline()        # reception d'une ligne (jusqu'au \n)
leak = io.recv(10)          # specifier le nombre de bytes a recevoir
leak = io.recvuntil(b":")   # specifier jusqu'a quand recevoir
leak = io.recvall()         # recevoir jusqu'a l'EOF
```

De même, plusieurs fonctions permettent d'envoyer des données au processus :

```python
io.sendline(b"AAAA")               # envoie la byte string + \n
io.send(b"AAAA")                   # pareil que sendline mais n'ajoute pas de \n
io.sendlineafter(b": ", b"AAAA")   # equivalent de recvuntil() puis sendline()
io.sendafter(b": ", b"AAAA")       # pareil que sendlineafter mais sans \n
```

À la fin de l'exploitation, il est possible d'obtenir un shell interactif :

```python
io.interactive()
```

## Shellcode

Pwntools offre deux fonctions pour faciliter l'assemblage et le
désassemblage de code.

```python
context.arch = "amd64"

def main():
    assembly = asm('''
        xor rdx, rdx
        push rdx
        mov rbx, 0x68732f6e69622f
        push rbx
        push rsp
        pop rdi
        xor rsi, rsi
        mov eax, 0x59
        syscall
    ''')
    print(f"shellcode {assembly}")

    disassembly = disasm(b'H\xb8\xef\xbe\xad\xde\xef\xbe\xad\xde')
    print(f"disassembly {disassembly}")

# assembly    b'H1\xd2RH\xbb/bin/sh\x00ST_H1\xf6\xb8Y\x00\x00\x00\x0f\x05'
# disassembly    0:   48 b8 ef be ad de ef be ad de   movabs rax, 0xdeadbeefdeadbeef
```

Il est aussi possible de générer automatiquement un shellcode avec
Pwntools :

```python
shellcode = shellcraft.sh()
shellcode = asm(shellcraft.sh())
```

## `pack`/`unpack`

Lors de l'exploitation d'un binaire, il est souvent nécessaire de convertir
des entiers en séquences d'octets (ou inversement), par exemple pour
envoyer ou recevoir des adresses.

```python
p32(0xdeadbeef)              # b'\xef\xbe\xad\xde'
hex(u32(b'\xef\xbe\xad\xde')) # '0xdeadbeef'
```

La taille des entiers peut être modifiée avec `p{8|16|32|64}` et
`u{8|16|32|64}`.

## Résolution de symboles

Il est souvent nécessaire de faire fuiter une adresse de la libc ou du
binaire lui-même (selon les protections). Pwntools facilite la résolution
de symboles.

```python
libc = ELF("./libc.so.6")

def main():
    print(f"system offset {libc.sym['system']:#x}")
    libc.address = 0x00007ffff7dab000
    print(f"system address {libc.sym['system']:#x}")

# system offset 0x53110
# system address 0x7ffff7dfe110
```

Il est aussi possible de retrouver des entrées GOT et PLT :

```python
exe = ELF("./vuln")

def main():
    print(f"puts GOT {exe.got['puts']:#x}")
    print(f"puts PLT {exe.plt['puts']:#x}")

# puts GOT 0x404000
# puts PLT 0x401030
```

## ROP

Il est possible de générer des chaînes ROP automatiquement avec Pwntools,
si les gadgets nécessaires sont disponibles.

```python
# appel de fonction
libc.address = 0x00007ffff7dab000
rop = ROP(libc)
rop.call(libc.sym['system'], [next(libc.search(b"/bin/sh"))])
payload = rop.chain()

# retrouver des gadgets
rop.find_gadget(['pop rdi', 'ret'])
```

## Déboguer avec GDB

Pwntools facilite le débogage : il est possible d'attacher `gdb`
automatiquement au processus lancé par Pwntools.

```python
context.terminal = ['tmux', 'splitw', '-h']  # terminal dans lequel gdb sera execute
context.binary = exe = ELF("./vuln")
gdbscript = '''
    b* main
'''

io = gdb.debug([exe.path], gdbscript=gdbscript)  # lance le binaire directement sous gdb
# ou
io = process("./vuln")
gdb.attach(io, gdbscript=gdbscript)              # gdb s'attache au binaire deja lance
```

## Dans les labs de ce dépôt

- `pwpython` (pas `python3`) pour lancer un script qui importe `pwn`.
- Les labs 2 à 4 (`labs/02-heap-overflow/`, `labs/03-heap-arb-free/`,
  `labs/04-uaf-game/`) s'exploitent tous avec `process([exe.path])` en
  local ; seul le lab 3 a aussi un mode `remote(HOST, PORT)` contre le
  service Docker du challenge.
- Les labs 2 et 4 fournissent un squelette `bin/exploit.py` à compléter
  (cases `TODO N`, marquées `...`) : le sujet de chaque lab guide leur
  remplissage, pas besoin d'écrire le script entier depuis zéro.
- Si `pwpython exploit.py` échoue avec `ModuleNotFoundError: No module
  named 'pwn'`, reconstruis le conteneur (« Codespaces: Rebuild
  Container ») : voir les notes de `tp_heap_overflow` dans le cours pour le
  détail du bug de détection de venv déjà corrigé dans ce dépôt.
