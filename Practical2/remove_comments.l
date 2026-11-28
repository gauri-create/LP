%{
#include <stdio.h>
#include <stdlib.h>

extern FILE *yyin, *yyout;
%}

/* Exclusive start condition for multi-line comments */
%x BLOCK_COMMENT

%%

"//"[^\n]*          { /* Ignore singlae-line comments without consuming the newline */ }

"/*"                { BEGIN(BLOCK_COMMENT); /* Enter block comment state */ }
<BLOCK_COMMENT>"*/" { BEGIN(INITIAL);       /* Return to normal state */ }
<BLOCK_COMMENT>\n   { fprintf(yyout, "\n"); /* Preserve line numbers for multi-line comments */ }
<BLOCK_COMMENT>.    { /* Ignore all other characters inside block comment */ }

.                   { fprintf(yyout, "%s", yytext); }
\n                  { fprintf(yyout, "%s", yytext); }

%%

int main(int argc, char *argv[]) {
    if (argc != 3) {
        printf("Usage: %s <input_file.c> <output_file.c>\n", argv[0]);
        return 1;
    }

    yyin = fopen(argv[1], "r");
    if (!yyin) {
        perror("Error opening input file");
        return 1;
    }

    yyout = fopen(argv[2], "w");
    if (!yyout) {
        perror("Error opening output file");
        fclose(yyin);
        return 1;
    }

    yylex();

    fclose(yyin);
    fclose(yyout);
    
    printf("Comments removed successfully! Cleaned file saved as: %s\n", argv[2]);
    return 0;
}

int yywrap() {
    return 1;
}