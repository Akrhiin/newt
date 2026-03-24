NEWT: 'newton' math language
---
Tokens:
- NUMBER: numeric literals
- IDENT: variable names
- ASSIGN: variable assignment
- EQUALS: mathematical equality
- PLUS/MINUS/MULT/DIV: basic operators
- CARET: exponentiation
- LPAREN/RPAREN: grouping
- NEWLINE: statement terminator

---
PARSING

The grammar has three layers:
- [program]: a sequence of zero or more statements
- [statement]: one of three forms, each terminated by newline
    - [x := expr]: assigns the result of an expression to a variable
    - [expr = expr]: tests mathematical equality and prints true/false
    - [expr]: evaulates and prints a bare expression
- [expr]: standard arithmetic with a small symbol table for variable lookup

Operator precedence is declared explicitly (lowest to highest): '=' | '+','-' | '*','/' | 'unary minus' | '^'.  Exponentiation is right associative, so 2^3^2 correctly evaluates as 2^(3^2) = 512.
