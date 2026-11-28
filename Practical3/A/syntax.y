%{
#include <stdio.h>
#include <stdlib.h>
void yyerror(const char *s);
int yylex();
extern FILE *yyin;
%}

%token IDENTIFIER KEYWORD NUMBER OPERATOR

%%

program:
      statement_list
    ;

statement_list:
      statement_list statement
    | statement
    ;

statement:
      KEYWORD IDENTIFIER OPERATOR expression ';'   
    | IDENTIFIER OPERATOR expression ';'           
    | KEYWORD IDENTIFIER ';'                       
    ;

expression:
      expression OPERATOR term
    | term
    ;

term:
      IDENTIFIER
    | NUMBER
    ;

%%

void yyerror(const char *s) {
    // Silent or standard error handler
}

int main(int argc, char *argv[]) {
    if (argc > 1) {
        FILE *file = fopen(argv[1], "r");
        if (file) {
            yyin = file;
        }
    }
    yyparse();
    return 0;
}