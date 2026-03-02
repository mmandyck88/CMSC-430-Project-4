/* CMSC 430 Compiler Theory and Design
   Melissa Mandyck
   Project 4
   UMGC CITE
   Spring 2026 */

/* This file contains flex input file */

%{
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <vector>

using namespace std;

#include "types.h"
#include "listing.h"
#include "tokens.h"
%}

%option noyywrap

newline         (\r\n|\n)
ws          [ \t\r]+
comment     "//".*\n
dashcomment  "--".*\n
line        \n

id          [A-Za-z]([A-Za-z0-9_])*
digit       [0-9]
dec         {digit}+

hex         \#[0-9A-Fa-f]+
real        ({dec}"."{dec})|({dec}".")|("."{dec})

chrlit      \'[^\'\n]\'

punc        [\(\),:;]

%%

{ws}            { ECHO; }
{comment}       { ECHO; nextLine(); }
{dashcomment}   { ECHO; nextLine(); }
{line}          { ECHO; nextLine(); }

"=>"            { ECHO; return(ARROW); }
"&"             { ECHO; return(ANDOP); }


"<="            { ECHO; return(RELOP); }
">="            { ECHO; return(RELOP); }
"<>"            { ECHO; return(RELOP); }
"<"             { ECHO; return(RELOP); }
">"             { ECHO; return(RELOP); }
"="             { ECHO; return(RELOP); }


"+"             { ECHO; return(ADDOP); }
"-"             { ECHO; return(ADDOP); }
"*"             { ECHO; return(MULOP); }
"/"             { ECHO; return(MULOP); }


"%"             { ECHO; return('%'); }
"^"             { ECHO; return('^'); }
"~"             { ECHO; return('~'); }

{punc}          { ECHO; return(yytext[0]); }


begin           { ECHO; return(BEGIN_); }
case            { ECHO; return(CASE); }
character       { ECHO; return(CHARACTER); }
else            { ECHO; return(ELSE); }
end             { ECHO; return(END); }
endswitch       { ECHO; return(ENDSWITCH); }

endif           { ECHO; return(ENDIF); }
elsif           { ECHO; return(ELSIF); }
if              { ECHO; return(IF); }
then            { ECHO; return(THEN); }

fold            { ECHO; return(FOLD); }
left            { ECHO; return(LEFT); }
right           { ECHO; return(RIGHT); }
endfold         { ECHO; return(ENDFOLD); }

function        { ECHO; return(FUNCTION); }
integer         { ECHO; return(INTEGER); }
real            { ECHO; return(REAL); }
is              { ECHO; return(IS); }
list            { ECHO; return(LIST); }
of              { ECHO; return(OF); }
others          { ECHO; return(OTHERS); }
returns         { ECHO; return(RETURNS); }
switch          { ECHO; return(SWITCH); }
when            { ECHO; return(WHEN); }

{id}            {
                    ECHO;
                    yylval.iden = (CharPtr)malloc(yyleng + 1);
                    strcpy(yylval.iden, yytext);
                    return(IDENTIFIER);
                }

{hex}           { ECHO; yylval.type = INT_TYPE; return(INT_LITERAL); }
{real}          { ECHO; yylval.type = REAL_TYPE; return(REAL_LITERAL); }
{dec}           { ECHO; yylval.type = INT_TYPE; return(INT_LITERAL); }
{chrlit}        { ECHO; yylval.type = CHAR_TYPE; return(CHAR_LITERAL); }

.               { ECHO; appendError(LEXICAL, yytext); }

%%