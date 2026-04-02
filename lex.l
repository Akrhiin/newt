%{
    /* lex.l - lexer for basic arithmetic

        token names and YYSTYPE union are provided by calc.tab.h,
        generated when bison is run with the -d flag
    */
    #include <stdio.h>

    #include <stdlib.h>
    #include <string.h>
    #include "newt.tab.h"

%}

DIGIT       [0-9]
LETTER      [a-zA-Z_]
INTEGER     {DIGIT}+
FLOAT       {DIGIT}+"."{DIGIT}*|"."{DIGIT}+
NUMBER      {FLOAT}|{INTEGER}
IDENT       {LETTER}({LETTER}|{DIGIT})*
WHITESPACE  [ \t]+

%%

 /* Operators */
":="    { return ASSIGN; }
"="     { return EQ; }
"+"     { return PLUS; }
"-"     { return MINUS; }
"*"     { return STAR; }
"/"     { return SLASH; }
"^"     { return CARET; }
"("     { return LPAREN; }
")"     { return RPAREN; }
"{"     { return LBRACKET; }
"}"     { return RBRACKET; }
","     { return COMMA; }
"|"     { return UNION; }
"&"     { return INTERSECT; }
"\\"    { return SETDIFF; }
"#"     { return CARD; }
"in"    { return IN; } /* keyword - must come before IDENT rule */

 /* Literals & Identifiers */
{NUMBER} { 
            yylval.dval = atof(yytext);
            return NUMBER; 
         }
{IDENT}  { 
            strncpy(yylval.sval, yytext, sizeof(yylval.sval) - 1);
            yylval.sval[sizeof(yylval.sval) - 1] = '\0';
            return IDENT;
         }

 /* Whitespace & Newlines */
{WHITESPACE} { /* skip whitespace */ }
"\n"    { return NEWLINE; }

 /* Unrecognized characters */
.   {
        fprintf(stderr, "Unrecognized character: '%s'\n", yytext);
    }

%%

int yywrap(void) { return 1; }
