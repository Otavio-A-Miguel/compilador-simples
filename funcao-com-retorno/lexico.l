/*+-------------------------------------------------------------
 |            UNIFAL - Universidade Federal de Alfenas.
 |             BACHARELADO EM CIENCIA DA COMPUTACAO.
 | Trabalho..: Funcao com retorno
 | Disciplina: Teoria de Linguagens e Compiladores
 | Professor.: Luiz Eduardo da Silva
 | Alunos.....: Lucas Freire Mesquita e Otavio Augusto Miguel
 | Data......: 05/12/2026
 +-------------------------------------------------------------*/

/*---------------------------------------------------------------
 * Analisador lexico da linguagem Simples (Flex).
 * Cada padrao reconhecido devolve um token (T_...) para o
 * analisador sintatico. O texto de identificadores e numeros
 * fica guardado na variavel global atomo.
 *--------------------------------------------------------------*/
%{
#include "sintatico.h"
int nlinha = 1;      // numero da linha atual (usado nas mensagens de erro)
char atomo[30];      // texto do ultimo identificador ou numero lido
void yyerror(const char *);
%}

identificador [a-zA-Z]([a-zA-Z]|[0-9])*
numero [0-9]+
espaco [ \t\r]+
novalinha [\n]

%x coment

%%
programa          { return T_PROG; }
inicio            { return T_INICIO; }
fimprograma       { return T_FIM; }
leia              { return T_LEIA; }
escreva           { return T_ESCREVA; }
se                { return T_SE; }
entao             { return T_ENTAO; }
senao             { return T_SENAO; }
fimse             { return T_FIMSE; }
enquanto          { return T_ENQTO; }
faca              { return T_FACA; }
fimenquanto       { return T_FIMENQTO; }

fn                { return T_FN; }
fimfn             { return T_FIMFN; }
retorne           { return T_RETORNE; }

inteiro           { return T_INTEIRO; }
logico            { return T_LOGICO; }

V                 { return T_V; }
F                 { return T_F; }

"+"               { return T_MAIS; }
"-"               { return T_MENOS; }
"*"               { return T_VEZES; }
div               { return T_DIV; }
">"               { return T_MAIOR; }
"<"               { return T_MENOR; }
"="               { return T_IGUAL; }
e                 { return T_E; }
ou                { return T_OU; }
nao               { return T_NAO; }
"<-"              { return T_ATRIB; }
"("               { return T_ABRE; }
")"               { return T_FECHA; }

"//".*            { /* comentario de linha: ignora */ }
"/*"              { BEGIN(coment); }
<coment>"*/"      { BEGIN(INITIAL); }
<coment>.         { }
<coment>\n        { nlinha++; }

{identificador}"(" {
                     /* nome de funcao: identificador colado no '('
                        (na declaracao e na chamada). O '(' faz parte
                        do token e e retirado do atomo. */
                     strcpy(atomo, yytext);
                     atomo[yyleng - 1] = 0;
                     return T_IDFUNC;
                  }
{identificador}   {
                     strcpy(atomo, yytext);
                     return T_IDENTIF;
                  }
{numero}          {
                     strcpy(atomo, yytext);
                     return T_NUMERO;
                  }
{espaco}          { }
{novalinha}       { nlinha++; }

.                 {
                     char msg[100];
                     sprintf(msg, "Simbolo %s desconhecido!", yytext);
                     yyerror(msg);
                  }
%%

int yywrap() {
  return 1;
}
