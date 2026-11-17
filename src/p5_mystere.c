#include <string.h>
#include <stdio.h>
int check(const char *code) {
    if (strlen(code) != 5) return 0;
    if (code[0] != 'C') return 0;
    if (code[1] != 'T') return 0;
    if (code[2] - code[1] != 5) return 0;
    if (code[3] != '2') return 0;
    if (code[4] != '6') return 0;
    return 1;
}
int main(int argc, char **argv) {
    if (argc < 2) { printf("usage: %s <code>\n", argv[0]); return 1; }
    if (check(argv[1])) printf("accepte\n"); else printf("refuse\n");
    return 0;
}
