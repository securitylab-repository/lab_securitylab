#include <string.h>
void copy_in(const char *s) {
    char buf[16];
    strcpy(buf, s);
}
int main(int argc, char **argv) {
    if (argc > 1) copy_in(argv[1]);
    return 0;
}
