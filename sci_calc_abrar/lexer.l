%{
#include <iostream>
#include <cstdlib>
#include <string>
#include "parser.tab.h"

using namespace std;
%}

%option noyywrap

DIGIT       [0-9]
HEX_DIGIT   [0-9a-fA-F]
OCT_DIGIT   [0-7]
BIN_DIGIT   [01]

%%

[ \t]+                  ;
\n                      { return EOL; }

"0"[xX]{HEX_DIGIT}+     { yylval.dval = (double)strtoll(yytext + 2, nullptr, 16); return NUMBER; }
"0"[bB]{BIN_DIGIT}+     { yylval.dval = (double)strtoll(yytext + 2, nullptr, 2);  return NUMBER; }
"0"[oO]{OCT_DIGIT}+     { yylval.dval = (double)strtoll(yytext + 2, nullptr, 8);  return NUMBER; }

{DIGIT}+(\.{DIGIT}+)?([eE][+-]?{DIGIT}+)? {
                          yylval.dval = atof(yytext);
                          return NUMBER;
                        }

[aA][sS][iI][nN]        { return ASIN; }
[aA][cC][oO][sS]        { return ACOS; }
[aA][tT][aA][nN]        { return ATAN; }
[sS][iI][nN][hH]        { return SINH; }
[cC][oO][sS][hH]        { return COSH; }
[tT][aA][nN][hH]        { return TANH; }
[sS][iI][nN]            { return SIN; }
[cC][oO][sS]            { return COS; }
[tT][aA][nN]            { return TAN; }

[sS][qQ][rR][tT]        { return SQRT; }
[cC][bB][rR][tT]        { return CBRT; }
[aA][bB][sS]            { return ABS; }
[lL][oO][gG]            { return LOG; }
[lL][nN]                { return LN; }
[pP][oO][wW]            { return POW; }
[fF][aA][cC][tT]        { return FACT; }
"nPr"|"npr"             { return NPR; }
"nCr"|"ncr"             { return NCR; }

[dD][iI][fF][fF]        { return DIFF; }
[iI][nN][tT]            { return INTEG; }

[dD][eE][cC]([iI][mM][aA][lL])?   { return CMD_DEC; }
[bB][iI][nN]([aA][rR][yY])?       { return CMD_BIN; }
[hH][eE][xX]                      { return CMD_HEX; }
[oO][cC][tT]([aA][lL])?           { return CMD_OCT; }

[dD][eE][gG]            { return MODE_DEG; }
[rR][aA][dD]            { return MODE_RAD; }

[pP][iI]                { yylval.dval = 3.14159265358979323846; return NUMBER; }
"e"                     { yylval.dval = 2.71828182845904523536; return NUMBER; }
"x"|"X"                 { return VAR_X; }

"+"                     { return PLUS; }
"-"                     { return MINUS; }
"*"                     { return MUL; }
"/"                     { return DIV; }
"%"                     { return MOD; }
"^"                     { return CARET; }
"!"                     { return BANG; }
"("                     { return LPAREN; }
")"                     { return RPAREN; }
","                     { return COMMA; }

.                       { cerr << "Unknown character: " << yytext << endl; }

%%
