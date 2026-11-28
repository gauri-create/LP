#include <stdio.h>
#include <string.h>
#include <ctype.h>

int n;
char prod[10][10], first[10][10], follow[10][10];

void add(char *arr, char val) {
    if (!strchr(arr, val)) {
        int len = strlen(arr);
        arr[len] = val;
        arr[len + 1] = '\0';
    }
}

// Find where RHS starts (handles both '->' and '=')
int getRHSStart(char *p) {
    for (int i = 0; p[i] != '\0'; i++) {
        if (p[i] == '=' || p[i] == '>') return i + 1;
    }
    return 2;
}

void findFirst(char c, int p) {
    if (!isupper(c)) { add(first[p], c); return; }
    for (int i = 0; i < n; i++) {
        if (prod[i][0] == c) {
            int rhs = getRHSStart(prod[i]);
            if (prod[i][rhs] == '#') add(first[p], '#');
            else findFirst(prod[i][rhs], p);
        }
    }
}

void findFollow(char c, int p) {
    if (c == prod[0][0]) add(follow[p], '$');
    for (int i = 0; i < n; i++) {
        int rhs = getRHSStart(prod[i]);
        for (int j = rhs; prod[i][j] != '\0'; j++) {
            if (prod[i][j] == c) {
                if (prod[i][j + 1] != '\0') {
                    char next = prod[i][j + 1];
                    if (!isupper(next)) add(follow[p], next);
                    else {
                        for (int k = 0; first[next - 'A'][k] != '\0'; k++)
                            if (first[next - 'A'][k] != '#') add(follow[p], first[next - 'A'][k]);
                    }
                } else if (prod[i][0] != c) {
                    for(int k = 0; k < n; k++) if(prod[k][0] == prod[i][0]) findFollow(prod[i][0], p);
                }
            }
        }
    }
}

void printSpaceSeparated(char *setStr) {
    printf("{ ");
    for (int i = 0; setStr[i] != '\0'; i++) {
        printf("%c", setStr[i]);
        if (setStr[i + 1] != '\0') {
            printf(" ");
        }
    }
    printf(" }\n");
}

int main() {
    printf("Enter number of productions: ");
    if (scanf("%d", &n) != 1) return 1;

    printf("Enter productions (e.g., S->A or S=A):\n");
    for (int i = 0; i < n; i++) {
        scanf("%s", prod[i]);
    }

    for (int i = 0; i < n; i++) findFirst(prod[i][0], prod[i][0] - 'A');
    for (int i = 0; i < n; i++) findFollow(prod[i][0], prod[i][0] - 'A');

    // Print all FIRST sets
    printf("\n--- Computed FIRST Sets ---\n");
    for (int i = 0; i < n; i++) {
        char nt = prod[i][0];
        int printedBefore = 0;
        for(int k = 0; k < i; k++) {
            if(prod[k][0] == nt) { printedBefore = 1; break; }
        }
        if(!printedBefore) {
            printf("FIRST(%c) = ", nt);
            printSpaceSeparated(first[nt - 'A']);
        }
    }

    // Print all FOLLOW sets
    printf("\n--- Computed FOLLOW Sets ---\n");
    for (int i = 0; i < n; i++) {
        char nt = prod[i][0];
        int printedBefore = 0;
        for(int k = 0; k < i; k++) {
            if(prod[k][0] == nt) { printedBefore = 1; break; }
        }
        if(!printedBefore) {
            printf("FOLLOW(%c) = ", nt);
            printSpaceSeparated(follow[nt - 'A']);
        }
    }

    return 0;
}