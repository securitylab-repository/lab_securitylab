# TP 1 : lire et rétro-analyser un programme (version radare2)

Ce TP correspond au TP 1 du chapitre 1. Il se fait avec **radare2**, un désassembleur libre, déjà installé dans cet environnement. Le TP IDA du cours suit la même démarche, avec IDA installé par vos soins sur votre machine.

Les binaires sont des exécutables Windows (PE, x86-64) compilés avec MinGW. Ils sont dans ce dossier.

## Vérifier les fichiers

```
sha256sum -c SHA256SUMS
```

Le résultat doit être `OK` pour chaque fichier.

## Partie A : prise en main (20 min)

1. Ouvrez `p1_arith.exe` et lancez l'analyse complète :
   ```
   r2 -A p1_arith.exe
   ```
2. Dans radare2, listez les fonctions : `afl`. Repérez `dbg.main` et `dbg.add`. Les noms commencent par `dbg.` parce que radare2 lit les informations de débogage (DWARF) du binaire. Une fonction importée d'une bibliothèque, comme `strlen`, s'appelle `sym.strlen`.
3. Affichez le désassemblage de `add` : `pdf @ dbg.add`. Comparez avec le listing du chapitre (section « Lire une fonction, pas à pas »).
4. Passez en vue graphe de `add` : `VV @ dbg.add`. Touches utiles : `q` pour quitter, flèches pour naviguer, `Entrée` pour suivre un saut, `p` / `P` pour changer de mode d'affichage.
5. Dans `main`, repérez les deux instructions qui chargent `3` et `4` avant l'appel à `add`. Dans quels registres sont-elles ?

## Partie B : conditionnelle, boucle, pile (30 min)

1. `r2 -A p2_cond.exe`, puis `VV @ dbg.max`. Quelle branche correspond à `return a` ?
2. `r2 -A p3_loop.exe`, puis `pdf @ dbg.sum_to`. Repérez le saut qui revient en arrière : c'est le corps de la boucle. Combien de variables locales la fonction utilise-t-elle ?
3. `r2 -A p4_buffer.exe`, puis `pdf @ dbg.copy_in`. Retrouvez la taille du tampon (`lea rax, [rbp-0x10]`) et l'offset de l'adresse de retour.
4. Ce binaire est un exécutable Windows : vous ne pouvez pas le lancer dans ce conteneur, seulement l'analyser. La question « à partir de quelle longueur le programme plante » est traitée dans le cours (section sur la pile, octet par octet). Vous pouvez la vérifier sur votre machine Windows, si vous avez le droit de lancer ce binaire.

## Partie C : rétro-analyser un crackme (40 min)

1. `r2 -A p5_mystere.exe`, puis `afl` pour repérer `check`.
2. `VV @ dbg.check`. Suivez la chaîne de comparaisons bloc par bloc.
3. Une comparaison ne teste pas un caractère fixe, mais la différence entre deux caractères lus. Repérez-la.
4. Déduisez une chaîne de 5 caractères acceptée par `check`.
5. Vérifiez votre réponse : `p5_mystere.exe <votre_réponse>` doit afficher « accepte ». Ce test n'est pas faisable ici (exécutable Windows) : faites-le sur votre machine Windows, ou validez votre raisonnement sur le désassemblage.

## Partie D : analyser un ELF et un PE (30 min)

Cette partie applique les commandes `i*` aux deux formats. Le conteneur est un Debian : ses programmes système sont des ELF. On prend `/bin/cat` comme cible ELF et `p1_arith.exe` comme cible PE. On analyse sans exécuter les `.exe`.

### D1. Un ELF : `/bin/cat`

1. `file /bin/cat`, puis `r2 -A /bin/cat`. Avec `iI`, notez format, architecture, bits, endianness, `pic`, `nx`, `canary`. Le binaire est-il strippé ?
2. `ie` donne `entry0`. Affichez-le avec `pdf @ entry0` et repérez l'instruction qui charge l'adresse de `main` dans `rdi` avant l'appel à `__libc_start_main`.
3. `iS` : droits de `.text`, `.got`, `.data`. Y a-t-il une section à la fois inscriptible et exécutable ?
4. `iSS` : combien de segments `PT_LOAD`, avec quels droits ?
5. `il` et `ii` : bibliothèques et fonctions importées. Nommez trois imports et déduisez ce que fait le programme.
6. `izz~Usage` pour retrouver le message d'aide, puis `axt @ adresse` pour voir qui le référence (lancez `aaa` si rien ne sort).

### D2. Un PE : `p1_arith.exe`

7. `r2 -A p1_arith.exe`, puis `iI` et `iH` : format, système, `ImageBase`, point d'entrée.
8. `iS` : quelle section contient le code ? Les imports ?
9. `il` et `ii` : DLL et fonctions importées. Est-ce le mécanisme PLT/GOT ?
10. `afl~main` : pourquoi `main` est-il nommé directement ici ?

### D3. Comparer

Complétez le tableau (une ligne par critère, une colonne ELF, une colonne PE) : format et bits, point d'entrée, façon de trouver `main`, section du code, mécanisme des imports, bibliothèques, protections, strippé ou non.

### D4. Synthèse

Pour un binaire inconnu, quelles sont les trois premières commandes que vous tapez, et qu'apprend-on avec chacune ? Quelle commande donne la liste des imports sur les deux formats ?

En option : `rabin2 -I`, `rabin2 -S`, `rabin2 -i`, puis un fichier de commandes `audit.r2` lancé avec `r2 -q -i audit.r2`.

## Livrable

Une capture (ou un export texte) de la vue graphe de `check`, annotée, et la chaîne retrouvée en partie C, avec le raisonnement test par test, puis le tableau de comparaison ELF et PE de la partie D.

## Remarques

- Les adresses et les noms de symboles peuvent différer de ceux du cours : le compilateur utilisé ici est GCC 14 (MinGW), celui du cours GCC 13.
- Ne lancez jamais ces binaires en dehors d'un environnement isolé.
