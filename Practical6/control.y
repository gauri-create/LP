%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int yylex();
void yyerror(const char *s);

int temp_count = 0;
int label_count = 0;

// Label stack to safely track control flow jump destinations
int label_stack[100];
int top = -1;

void push_label(int l) {
    if (top < 99) label_stack[++top] = l;
}

int pop_label() {
    if (top >= 0) return label_stack[top--];
    return -1;
}

char* newtemp();
int newlabel();
void emit_label(int l);
%}

%union {
    char *str;
    int val;
}

%token <str> NUMBER ID
%token IF ELSE WHILE LE GE EQ NE
%type <str> expr condition

%left '+' '-'
%left '*' '/'

%%

program:
    stmt_list
    ;

stmt_list:
    stmt_list statement
    | /* empty */
    ;

statement:
    assignment ';'
    | if_stmt
    | while_stmt
    ;

assignment:
    ID '=' expr {
        printf("%s = %s\n", $1, $3);
    }
    ;

condition:
    expr '<' expr {
        char *t = newtemp();
        printf("%s = %s < %s\n", t, $1, $3);
        $$ = t;
    }
    | expr '>' expr {
        char *t = newtemp();
        printf("%s = %s > %s\n", t, $1, $3);
        $$ = t;
    }
    | expr LE expr {
        char *t = newtemp();
        printf("%s = %s <= %s\n", t, $1, $3);
        $$ = t;
    }
    | expr GE expr {
        char *t = newtemp();
        printf("%s = %s >= %s\n", t, $1, $3);
        $$ = t;
    }
    | expr EQ expr {
        char *t = newtemp();
        printf("%s = %s == %s\n", t, $1, $3);
        $$ = t;
    }
    | expr NE expr {
        char *t = newtemp();
        printf("%s = %s != %s\n", t, $1, $3);
        $$ = t;
    }
    ;

if_head:
    IF '(' condition ')' {
        int l1 = newlabel();
        printf("ifFalse %s goto L%d\n", $3, l1);
        push_label(l1);
    }
    ;

if_stmt:
    if_head '{' stmt_list '}' {
        int l1 = pop_label();
        emit_label(l1);
    }
    | if_head '{' stmt_list '}' {
        int l1 = pop_label();
        int l2 = newlabel();
        printf("goto L%d\n", l2);
        emit_label(l1);
        push_label(l2);
    } ELSE '{' stmt_list '}' {
        int l2 = pop_label();
        emit_label(l2);
    }
    ;

while_stmt:
    WHILE {
        int l1 = newlabel();
        emit_label(l1);
        push_label(l1);
    } '(' condition ')' {
        int l1 = label_stack[top];
        int l2 = newlabel();
        printf("ifFalse %s goto L%d\n", $4, l2);
        push_label(l2);
    } '{' stmt_list '}' {
        int l2 = pop_label();
        int l1 = pop_label();
        printf("goto L%d\n", l1);
        emit_label(l2);
    }
    ;

expr:
    expr '+' expr {
        char *t = newtemp();
        printf("%s = %s + %s\n", t, $1, $3);
        $$ = t;
    }
    | expr '-' expr {
        char *t = newtemp();
        printf("%s = %s - %s\n", t, $1, $3);
        $$ = t;
    }
    | expr '*' expr {
        char *t = newtemp();
        printf("%s = %s * %s\n", t, $1, $3);
        $$ = t;
    }
    | expr '/' expr {
        char *t = newtemp();
        printf("%s = %s / %s\n", t, $1, $3);
        $$ = t;
    }
    | '(' expr ')' {
        $$ = $2;
    }
    | NUMBER {
        $$ = $1;
    }
    | ID {
        $$ = $1;
    }
    ;

%%

char* newtemp() {
    char *t = malloc(10);
    sprintf(t, "t%d", temp_count++);
    return t;
}

int newlabel() {
    return label_count++;
}

void emit_label(int l) {
    printf("L%d:\n", l);
}

void yyerror(const char *s) {
    fprintf(stderr, "Error: %s\n", s);
}

int main() {
    printf("Enter statements:\n");
    yyparse();
    return 0;
}