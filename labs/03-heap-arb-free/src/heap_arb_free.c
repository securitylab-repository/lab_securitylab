#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAX_RULES 32
#define MAX_COMMENT_SIZE 0x100

typedef enum { ALLOW, DROP } action_t;
typedef enum { TCP, UDP, ICMP, ANY } proto_t;

typedef struct {
    uint32_t id;
    uint8_t priority;
    action_t action;
    proto_t proto;
    uint16_t port;
    char *comment;
} rule;

rule *rules[MAX_RULES];
uint32_t next_id = 1;

static rule *snapshot[MAX_RULES];
static int snapshot_valid = 0;

void setup() {
    setvbuf(stdout, NULL, _IONBF, 0);
    setvbuf(stdin, NULL, _IONBF, 0);
    setvbuf(stderr, NULL, _IONBF, 0);
}

const char *action_str(action_t a) { return a == ALLOW ? "ALLOW" : "DROP"; }

const char *proto_str(proto_t p) {
    switch (p) {
    case TCP:
        return "TCP";
    case UDP:
        return "UDP";
    case ICMP:
        return "ICMP";
    default:
        return "ANY";
    }
}

void menu(void) {
    puts("\n[netfilter] 1) Add rule");
    puts("[netfilter] 2) List rules");
    puts("[netfilter] 3) Delete rule");
    puts("[netfilter] 4) Flush all rules");
    puts("[netfilter] 5) Reload last config");
    puts("[netfilter] 6) Exit");
    printf("> ");
}

int read_num(void) {
    int n;
    scanf("%d", &n);
    getchar();
    return n;
}

void add_rule(void) {
    int slot = -1;
    for (int i = 0; i < MAX_RULES; i++) {
        if (!rules[i]) {
            slot = i;
            break;
        }
    }
    if (slot == -1) {
        puts("[netfilter] Rule table full");
        return;
    }

    rule *r = malloc(sizeof(rule));

    r->id = next_id++;
    r->priority = 0;
    r->action = ALLOW;
    r->proto = ANY;
    r->port = 0;
    r->comment = NULL;

    printf("[netfilter] Action (0=ALLOW, 1=DROP): ");
    int a = read_num();
    if (a != 0 && a != 1) {
        puts("[netfilter] Invalid action");
        free(r);
        return;
    }
    r->action = (action_t)a;

    printf("[netfilter] Protocol (0=TCP, 1=UDP, 2=ICMP, 3=ANY): ");
    int p = read_num();
    if (p < 0 || p > 3) {
        puts("[netfilter] Invalid protocol");
        free(r);
        return;
    }
    r->proto = (proto_t)p;

    printf("[netfilter] Port (0 for any): ");
    int port = read_num();
    if (port < 0 || port > 65535) {
        puts("[netfilter] Invalid port");
        free(r);
        return;
    }
    r->port = (uint16_t)port;

    printf("[netfilter] Priority (0-255): ");
    int prio = read_num();
    if (prio < 0 || prio > 255) {
        puts("[netfilter] Invalid priority");
        free(r);
        return;
    }
    r->priority = (uint8_t)prio;

    printf("[netfilter] Comment size: ");
    int comment_size = read_num();
    if (comment_size < 0 || comment_size > MAX_COMMENT_SIZE) {
        printf("[netfilter] Max comment size is %d\n", MAX_COMMENT_SIZE);
        free(r);
        return;
    }

    r->comment = malloc(comment_size);
    printf("[netfilter] Comment: ");
    fgets(r->comment, comment_size, stdin);
    r->comment[strcspn(r->comment, "\n")] = '\0';

    rules[slot] = r;
    printf("[netfilter] Rule #%u added (slot %d)\n", r->id, slot);
}

void list_rules(void) {
    int any = 0;
    for (int i = 0; i < MAX_RULES; i++) {
        if (!rules[i])
            continue;
        rule *r = rules[i];
        printf("[%d] id=%u prio=%u %s %s port=%u  \"%s\"\n", i, r->id,
               r->priority, action_str(r->action), proto_str(r->proto), r->port,
               r->comment ? r->comment : "");
        any = 1;
    }
    if (!any)
        puts("[netfilter] No rules");
}

void delete_rule(void) {
    printf("[netfilter] Rule slot to delete (0-%d): ", MAX_RULES - 1);
    int slot = read_num();
    if (slot < 0 || slot >= MAX_RULES || !rules[slot]) {
        puts("[netfilter] No rule in that slot");
        return;
    }

    rule *r = rules[slot];
    printf("[netfilter] Deleting rule #%u\n", r->id);
    rules[slot] = NULL;
    free(r->comment);
    free(r);
}

void flush_rules(void) {
    puts("[netfilter] Flushing all rules");

    printf("[netfilter] snapshot currect rules ? (0=no, 1=yes): ");
    int choice = read_num();
    if (choice < 0 || choice > 1) {
        puts("[netfilter] Invalid choice");
        return;
    } else if (choice == 1) {
        memcpy(snapshot, rules, sizeof(rules));
        snapshot_valid = 1;
    }

    for (int i = 0; i < MAX_RULES; i++) {
        if (!rules[i])
            continue;
        free(rules[i]->comment);
        free(rules[i]);
        rules[i] = NULL;
    }

    puts("[netfilter] Done");
}

void reload_config(void) {
    if (!snapshot_valid) {
        puts("[netfilter] No saved config to reload");
        return;
    }

    puts("[netfilter] Reloading last config...");

    memcpy(rules, snapshot, sizeof(snapshot));
    memset(snapshot, 0, sizeof(snapshot));
    snapshot_valid = 0;
    puts("[netfilter] Config restored");
}

int main(void) {
    setup();
    puts("netfilter v0.1 packet filter manager");
    while (1) {
        menu();
        switch (read_num()) {
        case 1:
            add_rule();
            break;
        case 2:
            list_rules();
            break;
        case 3:
            delete_rule();
            break;
        case 4:
            flush_rules();
            break;
        case 5:
            reload_config();
            break;
        case 6:
            return 0;
        default:
            puts("[netfilter] Unknown option");
        }
    }
    return 0;
}
