%{
#include <stdio.h>
#include <ctype.h>
%}

%%
[a-z]   { putchar(toupper(yytext[0])); }
[A-Z]   { putchar(tolower(yytext[0])); }
.|\n    { putchar(yytext[0]); }
%%

int yywrap() {
    return 1;
}

int main() {
    printf("Enter text (Press Ctrl+Z and then Enter to exit):\n\n");
    yylex();
    return 0;
}