%{
#include "calc.tab.h"
extern int yylval;
%}

%%
[0-9]+          { yylval = atoi(yytext); return NUMBER; }
[ \t]           ; /* Skip whitespace */
\n              { return 0; }
.               { return yytext[0]; }
%%

int yywrap() { return 1; }