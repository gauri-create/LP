%{
#include <stdio.h>

int id_count = 0;
int op_count = 0;
int valid = 1;
%}

%%
[0-9]+          { id_count++; printf("Integer (Identifier): %s\n", yytext); }
[+]|[*]         { op_count++; printf("Operator: %s\n", yytext); }
[ \t]           { /* Ignore spaces and tabs */ }
\n              { return 0; /* Stop scanning when Enter is pressed */ }
.               { valid = 0; printf("Invalid character: %s\n", yytext); }
%%

int yywrap() {
    return 1;
}

int main() {
    printf("Enter an arithmetic expression (e.g., 5 + 3 * 2):\n");
    yylex();

    printf("\n=============================\n");
    printf("       EXPRESSION SUMMARY    \n");
    printf("=============================\n");
    
    // A basic valid arithmetic expression must have identifiers = operators + 1
    if (valid && (id_count > 0) && (id_count == op_count + 1)) {
        printf("Status    : VALID Expression\n");
    } else {
        printf("Status    : INVALID Expression\n");
    }
    
    printf("Integers  : %d\n", id_count);
    printf("Operators : %d\n", op_count);
    printf("=============================\n");

    return 0;
}