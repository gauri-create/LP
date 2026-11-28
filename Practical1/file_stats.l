%{
#include <stdio.h>

int words = 0;
int spaces = 0;
int lines = 0;
%}

%%
\n            { lines++; }
[ \t]         { spaces++; }
[a-zA-Z0-9_]+ { words++; }
.             { /* Ignore all other characters */ }
%%

int yywrap() {
    return 1;
}

int main(int argc, char *argv[]) {
    if (argc > 1) {
        FILE *file = fopen(argv[1], "r");
        if (!file) {
            printf("Error: Could not open file '%s'\n", argv[1]);
            return 1;
        }
        yyin = file;
    } else {
        printf("Type text directly (Press Ctrl+Z then Enter to finish):\n\n");
    }

    yylex();

    printf("\n=============================\n");
    printf("        FILE SUMMARY         \n");
    printf("=============================\n");
    printf(" Lines  : %d\n", lines);
    printf(" Words  : %d\n", words);
    printf(" Spaces : %d\n", spaces);
    printf("=============================\n");

    return 0;
}