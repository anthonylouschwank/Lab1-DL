%{
#include <stdio.h>
#include <string.h>

int lineNumber = 1;      /* Current line number */
int columnPosition = 1;  /* Current column position */

void print_token(const char* type, const char* value) {
    printf("TOKEN: %-20s | VALOR: '%-15s' | Línea: %-3d | Columna: %-3d\n", 
           type, value, lineNumber, columnPosition);
}

void print_error(const char* message, const char* value) {
    fprintf(stderr, "ERROR Línea %d, Columna %d: %s - '%s'\n", 
            lineNumber, columnPosition, message, value);
}
%}

DIGIT       [0-9]
LETTER      [a-zA-Z_]
LETTER_EXT  [a-zA-Z0-9_]
IDENTIFIER  {LETTER}{LETTER_EXT}*
INTEGER     {DIGIT}+
DECIMAL     {DIGIT}+\.{DIGIT}+
EXPONENT    ({DIGIT}+|[0-9]*\.{DIGIT}+)[eE][+-]?{DIGIT}+
WHITESPACE  [ \t\r]
NEWLINE     \n
COMMENT     "//".*
MULTILINE_COMMENT "/*"([*]*[^*/])*"*/"

STRING_LITERAL \"([^\\\"]|\\.)*\"
CHAR_LITERAL  \'([^\\\']|\\.)*\'
BOOLEAN_LITERAL "true"|"false"
NULL_LITERAL  "null"

OPERATORS     "="|"+"|"-"|"*"|"/"|"%"|"<"|">"|"!"|"&"|"|"|"^"|"~"|"?"|":"
ASSIGN_OPS    "+="|"-="|"*="|"/="|"%="|"&="|"|="|"^="|"<<="|">>="|">>>="
INC_DEC_OPS   "++"|"--"
RELATIONAL    "=="|"!="|"<="|">="
SHIFT_OPS     "<<"|">>"|">>>"
LOGICAL_OPS   "&&"|"||"
SEPARATORS    ";"|"."|","|"("|")"|"{"|"}"|"["|"]"

%%

{BOOLEAN_LITERAL}  { 
    print_token("BOOLEAN", yytext); 
    columnPosition += yyleng; 
}

{NULL_LITERAL}  { 
    print_token("NULL", yytext); 
    columnPosition += yyleng; 
}

{EXPONENT}      { 
    print_token("EXPONENT", yytext); 
    columnPosition += yyleng; 
}

{DECIMAL}       { 
    print_token("DECIMAL", yytext); 
    columnPosition += yyleng; 
}

{INTEGER}       { 
    print_token("INTEGER", yytext); 
    columnPosition += yyleng; 
}

{STRING_LITERAL}  { 
    print_token("STRING", yytext); 
    columnPosition += yyleng; 
}

{CHAR_LITERAL}    { 
    print_token("CHAR", yytext); 
    columnPosition += yyleng; 
}

{IDENTIFIER}    { 
    print_token("IDENTIFIER", yytext); 
    columnPosition += yyleng; 
}

{INC_DEC_OPS}   { 
    print_token("INC_DEC", yytext); 
    columnPosition += yyleng; 
}

{ASSIGN_OPS}    { 
    print_token("ASSIGN_OP", yytext); 
    columnPosition += yyleng; 
}

{SHIFT_OPS}     { 
    print_token("SHIFT", yytext); 
    columnPosition += yyleng; 
}

{LOGICAL_OPS}   { 
    print_token("LOGICAL", yytext); 
    columnPosition += yyleng; 
}

{RELATIONAL}    { 
    print_token("RELATIONAL", yytext); 
    columnPosition += yyleng; 
}

{OPERATORS}     { 
    print_token("OPERATOR", yytext); 
    columnPosition += yyleng; 
}

{SEPARATORS}    { 
    print_token("SEPARATOR", yytext); 
    columnPosition += yyleng; 
}

{COMMENT}       { 
    print_token("COMMENT", yytext); 
    columnPosition += yyleng; 
}

{MULTILINE_COMMENT}  { 
    /* Contar líneas dentro del comentario */
    char* c = yytext;
    while (*c) {
        if (*c == '\n') {
            lineNumber++;
            columnPosition = 1;
        }
        c++;
    }
    print_token("MULTILINE_COMMENT", "..."); 
}

{WHITESPACE}+   { 
    columnPosition += yyleng; /* Ignorar whitespace */ 
}

{NEWLINE}       { 
    lineNumber++; 
    columnPosition = 1; 
}


.               { 
    print_error("Caracter no válido", yytext); 
    columnPosition++; 
}

%%

int yywrap() {
    return 1;  /* Fin del archivo */
}

int main(int argc, char **argv) {
    FILE *inputFile = NULL;
    
    printf("=== SCANNER DE JAVA CON FLEX (SIN KEYWORDS) ===\n");
    printf("Analizando ");
    
    if (argc > 1) {
        inputFile = fopen(argv[1], "r");
        if (!inputFile) {
            fprintf(stderr, "Error: No se puede abrir el archivo '%s'\n", argv[1]);
            return 1;
        }
        yyin = inputFile;
        printf("archivo: %s\n", argv[1]);
    } else {
        yyin = stdin;
        printf("entrada estándar (stdin)\n");
    }
    
    printf("Presiona Ctrl+D (Linux/Mac) o Ctrl+Z (Windows) para terminar\n\n");
    printf("%-22s | %-18s | %s\n", "TIPO", "VALOR", "UBICACIÓN");
    printf("%s\n", "---------------------------------------------------------------");
    
    yylex();
    
    if (inputFile) {
        fclose(inputFile);
    }
    
    printf("\n=== ANÁLISIS COMPLETADO ===\n");
    return 0;
}