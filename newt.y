%{
 /*
    calc.y - Bison grammar for basic arithmetic

    Supports:
        - Variable assignment       x := expr
        - Mathematical equality     expr = expr
        - Operators                 + - * / ^ (with standard precedence)
        - Unary minus               -expr
        - Parenthesized groups      ( expr )
        - Integer & float literals 
        - Multi-statement input
            ^newline-separated

    Build:
        bison -d calc.y
        flex lex.l
        gcc -o newt newt.tab.c lex.yy.c -lm
 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

 /* Symbol Table */
#define MAX_VARS 64

typedef struct {
    char name[64];
    double value;
} Variable;

static Variable symtab[MAX_VARS];
static int sym_count = 0;

static double var_get(const char *name) {
    for (int i = 0; i < sym_count; i++) {
        if (strcmp(symtab[i].name, name) == 0) {
            return symtab[i].value;
        }
    }
    fprintf(stderr, "Warning: undefined variable '%s', defaulting to 0\n", name);
    return 0.0;
}

static void var_set(const char *name, double value) {
    for (int i = 0; i < sym_count; i++) {
        if (strcmp(symtab[i].name, name) == 0) {
            symtab[i].value = value;
            return;
        }
    }
    if (sym_count >= MAX_VARS) {
        fprintf(stderr, "Error: symbol table full\n");
        return;
    }
    strncpy(symtab[sym_count].name, name, sizeof(symtab[sym_count].name) - 1);
    symtab[sym_count].value = value;
    sym_count++;
}

 /* Forward declarations */
int yylex(void);
void yyerror(const char *msg);
%}


 /* Token & Type declarations */
%union {
    double dval;    /* numeric value */
    char sval[64];  /* identifier name */
}

%token <dval>   NUMBER
%token <sval>   IDENT
%token          ASSIGN  /* := */
%token          EQ      /* =  */
%token          PLUS MINUS STAR SLASH SETDIFF CARET COMMA CARD
%token          LPAREN RPAREN LBRACKET RBRACKET
%token          UNION INTERSECT
%token          IN
%token          NEWLINE

%type  <dval>   expr

 /* Operator precedence */
%left EQ            /* mathematical equality */
%left IN
%left UNION
%left INTERSECT SETDIFF
%right CARD
%left PLUS MINUS    /* additive */
%left STAR SLASH    /* multiplicative */
%right UMINUS       /* unary minus (pseudo-token) */
%right CARET        /* exponentiation (right-assoc) */

%%

program
    :
    | program statement
    ;
statement
    : NEWLINE
    | IDENT ASSIGN expr NEWLINE
        {
            var_set($1, $3);
            printf(" %s := %g\n", $1, $3);
        }
    | expr EQ expr NEWLINE
        {
            if ($1 == $3)
                printf(" %g = %g (true)\n", $1, $3);
            else 
                printf(" %g != %g (false)\n", $1, $3);
        }
    | expr NEWLINE
        {
            printf(" = %g\n", $1);
        }
    | error NEWLINE
        {
            yyerrok;
        }
    ;

expr
    : NUMBER                    { $$ = $1; }
    | IDENT                     { $$ = var_get($1); }
    | expr PLUS expr            { $$ = $1 + $3; }
    | expr MINUS expr           { $$ = $1 - $3; }
    | expr STAR expr            { $$ = $1 * $3; }
    | expr SLASH expr           {
                                    if ($3 == 0.0) {
                                        fprintf(stderr, "Error: division by zero\n");
                                        $$ = 0.0;
                                    } else {
                                        $$ = $1 / $3;
                                    }
                                }
    | expr CARET expr           { $$ = pow($1, $3); }
    | MINUS expr %prec UMINUS   { $$ = -$2; }
    | LPAREN expr RPAREN        { $$ = $2; }

%%

 /* Error handling */
void yyerror(const char *msg) {
    fprintf(stderr, "Parse error: %s\n", msg);
}

 /* Entry point */
int main(int argc, char *argv[]) {
    extern FILE *yyin;

    if (argc > 1) {
        FILE *fp = fopen(argv[1], "r");
        if (!fp) {
            fprintf(stderr, "Cannot open file: %s\n", argv[1]);
            return 1;
        }
        yyin = fp;
    }

    printf("Arithmetic calculator (':=' assign | '=' equality)\n");
    printf("--------------------------------------------------\n");

    return yyparse();
}
