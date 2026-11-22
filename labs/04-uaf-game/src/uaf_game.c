/*
 * Filename:    uaf_game.c
 * Description: TP "panneau joueur" - use-after-free (UAF) introductif.
 *
 * Inspiré de la structure du challenge "Pown challenge" (uaf.c) de l'article
 * "Use After Free" de Pixis, hackndo.com (https://beta.hackndo.com/use-after-free/) :
 * meme idee (menu set / title / del / login / exit, pointeur non remis a NULL
 * apres free, flag d'administration dans la structure reutilisee), code et
 * noms entierement reecrits pour ce cours.
 *
 * Compilation (mêmes protections que celles citées par l'article source) :
 *   gcc -fPIE -fstack-protector-all -D_FORTIFY_SOURCE=2 -Wl,-z,now -Wl,-z,relro \
 *       -o uaf_game uaf_game.c
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAX_NAME 16
#define MAX_TITLE 128
#define MAX_LINE 192

typedef struct {
    char name[MAX_NAME];
    long isAdmin;
} player_t;

static player_t *player = NULL;
static char *title = NULL;
static int player_freed = 1;   /* vaut 1 tant qu'aucun joueur n'est encore alloue */
static int title_freed = 1;

static void print_menu(void) {
    printf("\n== PANNEAU JOUEUR ==\n");
    printf("Joueur : %s\n", player ? "(defini)" : "(non defini)");
    printf("Titre  : %s\n", title ? title : "(non defini)");
    printf("--------------------\n");
    printf("  set <nom>     - definir le nom du joueur (2 a %d caracteres)\n", MAX_NAME - 1);
    printf("  title <texte> - definir le titre de la partie\n");
    printf("  del           - supprimer le joueur courant\n");
    printf("  login         - [ZONE ADMIN] se connecter avec le joueur courant\n");
    printf("  exit          - quitter\n> ");
}

static void cmd_set(const char *arg) {
    size_t len = strlen(arg);
    if (len < 2 || len > MAX_NAME - 1) {
        printf("Nom invalide (2 a %d caracteres).\n", MAX_NAME - 1);
        return;
    }
    if (player != NULL && !player_freed) {
        free(player);
    }
    player = malloc(sizeof(player_t));
    memset(player, 0, sizeof(player_t));
    strncpy(player->name, arg, len);
    player->isAdmin = 0;
    player_freed = 0;
    printf("Joueur '%s' cree.\n", player->name);
}

static void cmd_title(const char *arg) {
    size_t len = strlen(arg);
    if (len == 0 || len > MAX_TITLE - 1) {
        printf("Titre invalide (1 a %d caracteres).\n", MAX_TITLE - 1);
        return;
    }
    if (title != NULL && !title_freed) {
        free(title);
    }
    title = malloc(len + 1);
    memcpy(title, arg, len + 1);
    title_freed = 0;
    printf("Titre mis a jour.\n");
}

static void cmd_del(void) {
    if (player == NULL || player_freed) {
        printf("Aucun joueur a supprimer.\n");
        return;
    }
    free(player);
    player_freed = 1;
    printf("Joueur supprime.\n");
    /* BUG : `player` n'est jamais remis a NULL ici. */
}

static void cmd_login(void) {
    if (player == NULL) {
        printf("Aucun joueur defini.\n");
        return;
    }
    if (player->isAdmin) {
        printf("Bravo, vous etes administrateur !\n");
        FILE *f = fopen("flag.txt", "r");
        if (f) {
            char buf[128] = {0};
            if (fgets(buf, sizeof(buf), f)) printf("%s", buf);
            fclose(f);
        } else {
            printf("FLAG{demo_locale_sans_fichier_flag}\n");
        }
    } else {
        printf("Acces refuse : ce joueur n'est pas administrateur.\n");
    }
}

static void cmd_exit(void) {
    if (player != NULL && !player_freed) free(player);
    if (title != NULL && !title_freed) free(title);
    printf("Au revoir !\n");
    exit(0);
}

int main(void) {
    char line[MAX_LINE];
    setvbuf(stdout, NULL, _IONBF, 0);

    while (1) {
        print_menu();
        if (!fgets(line, sizeof(line), stdin)) break;
        line[strcspn(line, "\n")] = 0;

        if (strncmp(line, "set ", 4) == 0) {
            cmd_set(line + 4);
        } else if (strncmp(line, "title ", 6) == 0) {
            cmd_title(line + 6);
        } else if (strcmp(line, "del") == 0) {
            cmd_del();
        } else if (strcmp(line, "login") == 0) {
            cmd_login();
        } else if (strcmp(line, "exit") == 0) {
            cmd_exit();
        } else {
            printf("Commande inconnue.\n");
        }
    }
    return 0;
}
