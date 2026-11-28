%{
#include "y.tab.h"
#include <stdlib.h>
#include <string.h>
extern char *yytext;
%}

%%
"if"            { return IF; }
"else"          { return ELSE; }
"while"         { return WHILE; }
[0-9]+          { yylval.str = strdup(yytext); return NUMBER; }
[a-zA-Z][a-zA-Z0-9]* { yylval.str = strdup(yytext); return ID; }
"<="            { return LE; }
">="            { return GE; }
"=="            { return EQ; }
"!="            { return NE; }
[ \t\n]         ; /* Skip whitespace and newlines */
.               { return yytext[0]; }
%%

int yywrap() {
    return 1;
}