/* CMSC 430 Compiler Theory and Design
   Melissa Mandyck
   Project 4
   UMGC CITE
   Spring 2026
   
   Project 4 Parser with semantic actions for static semantic errors */

%{
#include <string>
#include <vector>

using namespace std;

#include "types.h"
#include "listing.h"
#include "symbols.h"

int yylex();
void yyerror(const char* message);

Types find(Symbols<Types>& table, CharPtr identifier, string tableName);

Symbols<Types> scalars; // scalar -> type
Symbols<Types> lists;   // list name -> element type

%}

%define parse.error verbose

%union {
    CharPtr iden;
    Types type;
}

%token <iden> IDENTIFIER
%token <type> INT_LITERAL REAL_LITERAL CHAR_LITERAL

%token ADDOP MULOP RELOP ANDOP ARROW

%token BEGIN_ CASE CHARACTER ELSE END ENDSWITCH FUNCTION INTEGER IS LIST OF OTHERS
      RETURNS SWITCH WHEN REAL

%token IF THEN ELSIF ENDIF
%token FOLD LEFT RIGHT ENDFOLD

%type <type> function function_header variables variable
%type <type> body statement_
%type <type> statement expression term primary
%type <type> condition relation
%type <type> cases case
%type <type> type list list_elems
%type <type> if_stmt elsif_parts else_part fold_stmt
%type <type> fold_dir fold_op

%%

function:
    function_header variables body
    {
        checkFunctionReturn($1, $3);
        $$ = $1;
    }
;

function_header:
    FUNCTION IDENTIFIER RETURNS type ';'
    {
        $$ = $4;
    }
;

type:
      INTEGER   { $$ = INT_TYPE; }
    | REAL      { $$ = REAL_TYPE; }
    | CHARACTER { $$ = CHAR_TYPE; }
;


variables:
      variables variable
      {
          $$ = $2; /* value unused, but keep typed nonterminal happy */
      }
    | %empty
      {
          $$ = NONE;
      }
;

variable:
    IDENTIFIER ':' type IS statement ';'
    {
        Types dummy;
        if (scalars.find($1, dummy))
            appendError(DUPLICATE_IDENTIFIER, string("Scalar ") + $1);
        else {
            checkAssignment($3, $5, "Variable Initialization");
            scalars.insert($1, $3);
        }
        $$ = $3;
    }
  |
    IDENTIFIER ':' LIST OF type IS list ';'
    {
        Types dummy;
        if (lists.find($1, dummy))
            appendError(DUPLICATE_IDENTIFIER, string("List ") + $1);
        else {
            // list returns literal element type; must match declared element type
            checkListTypeMatch($5, $7);
            lists.insert($1, $5);
        }
        $$ = $5;
    }
;

list:
    '(' list_elems ')'
    {
        $$ = $2; // element type
    }
;

list_elems:
      list_elems ',' expression
      {
          $$ = checkListElements($1, $3);
      }
    | expression
      {
          $$ = $1;
      }
;

body:
    BEGIN_ statement_ END ';'
    {
        $$ = $2; // type of last statement
    }
;

statement_:
      statement ';' { $$ = $1; }
    | error ';'     { $$ = MISMATCH; }
;

statement:
      expression { $$ = $1; }
    | WHEN condition ',' expression ':' expression
      { $$ = checkWhen($4, $6); }
    | SWITCH expression IS cases OTHERS ARROW statement ';' ENDSWITCH
      { $$ = checkSwitch($2, $4, $7); }
    | if_stmt
      { $$ = $1; }
    | fold_stmt
      { $$ = $1; }
;

cases:
      cases case { $$ = checkCases($1, $2); }
    | %empty     { $$ = NONE; }
;

case:
    CASE INT_LITERAL ARROW statement ';' { $$ = $4; }
;

condition:
      condition ANDOP relation { $$ = INT_TYPE; }
    | relation                 { $$ = $1; }
;

relation:
      '(' condition ')'            { $$ = $2; }
    | expression RELOP expression  { $$ = checkRelational($1, $3); }
;


expression:
      expression ADDOP term { $$ = checkArithmetic($1, $3); }
    | term                  { $$ = $1; }
;

term:
      term MULOP primary { $$ = checkArithmetic($1, $3); }
    | term '%' primary   { $$ = checkRemainder($1, $3); }
    | primary            { $$ = $1; }
;

primary:
      '(' expression ')' { $$ = $2; }
    | INT_LITERAL        { $$ = $1; }
    | REAL_LITERAL       { $$ = $1; }
    | CHAR_LITERAL       { $$ = $1; }
    | '~' primary        { $$ = checkUnaryNumeric($2); }
    | primary '^' primary{ $$ = checkArithmetic($1, $3); }
    | IDENTIFIER '(' expression ')'
      {
          checkSubscript($3);
          $$ = find(lists, $1, "List");
      }
    | IDENTIFIER
      {
          $$ = find(scalars, $1, "Scalar");
      }
;


if_stmt:
    IF condition THEN statement ';' elsif_parts else_part ENDIF
    {
        Types base = $4;        /* THEN type */
        Types es = $6;          /* combined elsif type or NONE */
        Types el = $7;          /* else type or NONE */

        /* If there were elsif parts, merge them with THEN */
        if (es != NONE)
            base = checkIfBranches(base, es);

        /* If there is an else part, merge it too */
        if (el != NONE)
            base = checkIfBranches(base, el);

        $$ = base;
    }
;

elsif_parts:
      elsif_parts ELSIF condition THEN statement ';'
      {
          if ($1 == NONE) $$ = $5;
          else            $$ = checkIfBranches($1, $5);
      }
    | %empty
      {
          $$ = NONE;
      }
;

else_part:
      ELSE statement ';'
      {
          $$ = $2;
      }
    | %empty
      {
          $$ = NONE;
      }
;


fold_stmt:
    FOLD fold_dir fold_op list ENDFOLD
    {
        $$ = checkFold($4); // list element type must be numeric
    }
;

fold_dir:
      LEFT  { $$ = NONE; }
    | RIGHT { $$ = NONE; }
;

fold_op:
      ADDOP { $$ = NONE; }
    | MULOP { $$ = NONE; }
;

%%

Types find(Symbols<Types>& table, CharPtr identifier, string tableName) {
    Types type;
    if (!table.find(identifier, type)) {
        appendError(UNDECLARED, tableName + " " + identifier);
        return MISMATCH;
    }
    return type;
}

void yyerror(const char* message) {
    appendError(SYNTAX, message);
}

int main(int argc, char *argv[]) {
    firstLine();
    yyparse();
    lastLine();
    return 0;
}