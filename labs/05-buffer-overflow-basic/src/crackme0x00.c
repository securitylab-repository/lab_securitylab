#include <stdio.h>
#include <string.h>
#include <stdlib.h>

/* glibc recente ne declare plus gets() dans <stdio.h> (fonction retiree du
 * standard C), mais le symbole existe toujours dans la bibliotheque : on la
 * redeclare nous-memes pour pouvoir l'utiliser volontairement. */
extern char *gets(char *s);

/* Affiche le message de succès puis termine proprement. L'appel a exit()
 * (plutot qu'un simple retour) est volontaire : atteinte par un saut direct
 * (sans un vrai `call`), cette fonction n'a pas d'adresse de retour valide a
 * lui rendre, exit() evite donc tout `ret` hasardeux apres l'affichage, et
 * garantit que le message est bien vide le tampon de sortie avant de quitter. */
void win_password(void) {
  puts("Password OK :)");
  exit(0);
}

/* Jamais atteint en exécution normale (argc vaut 1 quand le binaire est
 * lancé sans argument) : gcc -O0 compile quand même cet appel, ce qui lui
 * donne une adresse fixe, utilisable comme cible de saut. Termine aussi par
 * exit(), pour la meme raison que win_password(). */
void reveal_flag(void) {
  FILE *f = fopen("flag.txt", "r");
  char buf[128];
  if (f && fgets(buf, sizeof(buf), f)) {
    printf("%s", buf);
  } else {
    puts("flag.txt introuvable");
  }
  if (f) fclose(f);
  exit(0);
}

int main(int argc, char **argv) {
  char buf[16];
  char password[32] = "s3cr3t_p4ssw0rd!";

  if (argc == 1337) {
    reveal_flag();
  }

  printf("Enter password: ");
  fflush(stdout);
  gets(buf); /* CWE-242 : aucune limite de taille, volontairement conservee */

  if (strcmp(buf, password) == 0) {
    win_password();
  } else {
    puts("Wrong password");
  }

  return 0;
}
