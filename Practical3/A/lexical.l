%{
#include "y.tab.h"
extern int yylval;
%}

%%
"int"|"float"|"char"|"double"|"void"|"if"|"else"|"while"|"for"  { 
    printf("%s => keyword\n", yytext);
    return KEYWORD; 
}

[a-zA-Z_][a-zA-Z0-9_]*  { 
    printf("%s => identifier\n", yytext);
    return IDENTIFIER; 
}

[0-9]+(\.[0-9]+)?  { 
    printf("%s => number\n", yytext);
    return NUMBER; 
}

"+"|"-"|"*"|"/"|"="  { 
    printf("%s => operator\n", yytext);
    return OPERATOR; 
}

";"  { 
    printf("%s => punctuation\n", yytext);
    return ';'; 
}

[ \t\n]  { /* Skip whitespace */ }

.  { 
    printf("%s => unknown\n", yytext);
    return yytext[0]; 
}
%%

int yywrap() {
    return 1;
}