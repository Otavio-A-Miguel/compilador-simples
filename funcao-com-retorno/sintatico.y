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
 * Analisador sintatico da linguagem Simples (Bison), com as
 * acoes semanticas que verificam tipos e geram o codigo da MVS.
 * Extensao: funcoes no estilo C (fn ... fimfn) com o comando
 * retorne, que pode aparecer em varios pontos da funcao.
 *--------------------------------------------------------------*/
%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "lexico.c"
#include "utils.c"

extern FILE *yyin;   // arquivo de entrada (.simples)
extern FILE *yyout;  // arquivo de saida (.mvs)
extern int nlinha;   // numero da linha
int contavar = 0;    // contador de variaveis do escopo atual
int rotulo = 0;      // contador de rotulos
int tipo;            // tipo da variavel
char escopo = 'G';   // escopo atual: 'G' global, 'L' dentro de funcao
int posfunc = -1;    // posicao na tabela da funcao sendo compilada
                     // (-1 = fora de funcao, no programa principal)
#define DEBUG(x)

// Mensagens de erro de sintaxe do Bison em portugues (funciona do Bison 3.5 em diante)
static const char *traduz(const char *msg)
{
    static const char *ingles[] = {
        "syntax error",
        "syntax error, unexpected %s",
        "syntax error, unexpected %s, expecting %s",
        "syntax error, unexpected %s, expecting %s or %s",
        "syntax error, unexpected %s, expecting %s or %s or %s",
        "syntax error, unexpected %s, expecting %s or %s or %s or %s",
        "memory exhausted"
    };
    static const char *portugues[] = {
        "Erro de sintaxe",
        "Erro de sintaxe: encontrou %s",
        "Erro de sintaxe: encontrou %s, esperava %s",
        "Erro de sintaxe: encontrou %s, esperava %s ou %s",
        "Erro de sintaxe: encontrou %s, esperava %s ou %s ou %s",
        "Erro de sintaxe: encontrou %s, esperava %s ou %s ou %s ou %s",
        "Memoria esgotada"
    };
    for (int i = 0; i < 7; i++)
        if (strcmp(msg, ingles[i]) == 0)
            return portugues[i];
    return msg;
}
#define YY_(msg) traduz(msg)

%}

%token T_FIMARQ 0  "fim do arquivo"
%token T_PROG     "programa"
%token T_INICIO   "inicio"
%token T_FIM      "fimprograma"
%token T_IDENTIF  "identificador"
%token T_LEIA     "leia"
%token T_ESCREVA  "escreva"
%token T_ENQTO    "enquanto"
%token T_FACA     "faca"
%token T_FIMENQTO "fimenquanto"
%token T_SE       "se"
%token T_ENTAO    "entao"
%token T_SENAO    "senao"
%token T_FIMSE    "fimse"
%token T_ATRIB    "<-"
%token T_VEZES    "*"
%token T_DIV      "div"
%token T_MAIS     "+"
%token T_MENOS    "-"
%token T_MAIOR    ">"
%token T_MENOR    "<"
%token T_IGUAL    "="
%token T_E        "e"
%token T_OU       "ou"
%token T_V        "V"
%token T_F        "F"
%token T_NUMERO   "numero"
%token T_NAO      "nao"
%token T_ABRE     "("
%token T_FECHA    ")"
%token T_LOGICO   "logico"
%token T_INTEIRO  "inteiro"
%token T_FN       "fn"
%token T_FIMFN    "fimfn"
%token T_RETORNE  "retorne"
%token T_IDFUNC   "nome de funcao"

%define parse.error verbose

%start programa

%left T_E T_OU
%left T_IGUAL
%left T_MAIOR T_MENOR
%left T_MAIS T_MENOS
%left T_VEZES T_DIV

%%
programa
    : cabecalho
         { fprintf(yyout, "\tINPP\n"); }
      variaveis
         {
            DEBUG(mostratabela();)
            empilha(contavar, 'c');
            if (contavar > 0)
               fprintf(yyout, "\tAMEM\t%d\n", contavar);
         }
      rotinas
      T_INICIO lista_comandos T_FIM
         {
            int conta = desempilha('c');
            if (conta > 0)
               fprintf(yyout, "\tDMEM\t%d\n", conta);
            fprintf(yyout, "\tFIMP\n");
         }
    ;

cabecalho
    : T_PROG T_IDENTIF
    ;

variaveis
    : /* vazio */
    | declaracao_variaveis
    ;

declaracao_variaveis
    : tipo lista_variaveis declaracao_variaveis
    | tipo lista_variaveis
    ;

tipo
    : T_LOGICO
      { tipo = LOG; }
    | T_INTEIRO
      { tipo = INT; }
    ;

lista_variaveis
    : lista_variaveis T_IDENTIF
      {
        strcpy(elemtab.nome, atomo);
        elemtab.tipo = tipo;
        elemtab.end = contavar;
        elemtab.esc = escopo;
        elemtab.cat = VAR;
        inseresimbolo(elemtab);
        contavar++;
      }
    | T_IDENTIF
      {
        strcpy(elemtab.nome, atomo);
        elemtab.tipo = tipo;
        elemtab.end = contavar;
        elemtab.esc = escopo;
        elemtab.cat = VAR;
        inseresimbolo(elemtab);
        contavar++;
      }
    ;

/*---------------------------------------------------------------
 * Funcoes. O codigo das funcoes fica entre o DSVS L0 e o L0 NADA,
 * para que a execucao pule direto para o programa principal.
 *--------------------------------------------------------------*/
rotinas
    : /* vazio */
    |   { fprintf(yyout, "\tDSVS\tL0\n"); }
      lista_rotinas
        { fprintf(yyout, "L0\tNADA\n"); }
    ;

lista_rotinas
    : lista_rotinas funcao
    | funcao
    ;

funcao
    : T_FN tipo T_IDFUNC
        {
            strcpy(elemtab.nome, atomo);
            elemtab.tipo = tipo;
            elemtab.esc = 'G';
            elemtab.cat = FUN;
            elemtab.rot = ++rotulo;
            elemtab.npar = 0;
            inseresimbolo(elemtab);
            posfunc = topotab;
            escopo = 'L';
            contavar = 0;
            fprintf(yyout, "L%d\tENSP\n", rotulo);
        }
      lista_parametros T_FECHA
        {
            ajustaparametros(posfunc);
        }
      variaveis
        {
            DEBUG(mostratabela();)
            if (contavar > 0)
                fprintf(yyout, "\tAMEM\t%d\n", contavar);
        }
      T_INICIO lista_comandos T_FIMFN
        {
            removelocais();
            escopo = 'G';
            posfunc = -1;
        }
    ;

lista_parametros
    : /* vazio */
    | lista_parametros parametro
    ;

parametro
    : tipo T_IDENTIF
        {
            // o endereco (negativo) do parametro so e calculado
            // no ')' por ajustaparametros, quando se sabe o npar
            strcpy(elemtab.nome, atomo);
            elemtab.tipo = tipo;
            elemtab.esc = 'L';
            elemtab.cat = PAR;
            inseresimbolo(elemtab);
            if (tabsimb[posfunc].npar == MAXPAR)
                yyerror("Funcao com parametros demais");
            tabsimb[posfunc].par[tabsimb[posfunc].npar] = tipo;
            tabsimb[posfunc].npar++;
        }
    ;

lista_comandos
    : /* vazio */
    | comando lista_comandos
    ;

comando
    : leitura
    | escrita
    | repeticao
    | selecao
    | atribuicao
    | retorno
    ;

leitura
    : T_LEIA T_IDENTIF
       {
        int pos = buscasimbolo(atomo);
        if (tabsimb[pos].cat == FUN)
            yyerror("Nao se pode ler valor para uma funcao");
        fprintf(yyout, "\tLEIA\n");
        if (tabsimb[pos].esc == 'G')
            fprintf(yyout, "\tARZG\t%d\n", tabsimb[pos].end);
        else
            fprintf(yyout, "\tARZL\t%d\n", tabsimb[pos].end);
       }
    ;

escrita
    : T_ESCREVA expressao
       {
        int t = desempilha('t');
        fprintf(yyout, "\tESCR\n");
       }
    ;

repeticao
    : T_ENQTO
        {
            fprintf(yyout, "L%d\tNADA\n", ++rotulo);
            empilha(rotulo, 'r');
        }
      expressao
      T_FACA
        {
            int t = desempilha('t');
            if (t != LOG)
                yyerror("Incompatibilidade de tipo na repeticao");
            fprintf(yyout, "\tDSVF\tL%d\n", ++rotulo);
            empilha(rotulo, 'r');
        }
      lista_comandos
      T_FIMENQTO
        {
            int y = desempilha('r');
            int x = desempilha('r');
            fprintf(yyout, "\tDSVS\tL%d\n", x);
            fprintf(yyout, "L%d\tNADA\n", y);
        }
    ;

selecao
    : T_SE expressao T_ENTAO
        {
            int t = desempilha('t');
            if (t != LOG)
                yyerror("Incompatibilidade de tipo na selecao");
            fprintf(yyout, "\tDSVF\tL%d\n", ++rotulo);
            empilha(rotulo, 'r');
        }
      lista_comandos T_SENAO
        {
            int x = desempilha('r');
            fprintf(yyout, "\tDSVS\tL%d\n", ++rotulo);
            fprintf(yyout, "L%d\tNADA\n", x);
            empilha(rotulo, 'r');
        }
      lista_comandos T_FIMSE
        {
            int y = desempilha('r');
            fprintf(yyout, "L%d\tNADA\n", y);
        }
    ;

atribuicao
    : T_IDENTIF
        {
            int pos = buscasimbolo(atomo);
            if (tabsimb[pos].cat == FUN)
                yyerror("Nao se pode atribuir valor a uma funcao (use retorne)");
            empilha(pos, 'p');
        }
      T_ATRIB expressao
        {
            DEBUG(mostrapilha();)
            int t = desempilha('t');
            int pos = desempilha('p');
            if (t != tabsimb[pos].tipo)
                yyerror("Incompatibilidade de tipos na atribuicao");
            if (tabsimb[pos].esc == 'G')
                fprintf(yyout, "\tARZG\t%d\n", tabsimb[pos].end);
            else
                fprintf(yyout, "\tARZL\t%d\n", tabsimb[pos].end);
        }
    ;

/*---------------------------------------------------------------
 * retorne expressao: guarda o valor na posicao de retorno,
 * libera as variaveis locais e sai da funcao.
 *--------------------------------------------------------------*/
retorno
    : T_RETORNE expressao
        {
            int t = desempilha('t');
            if (posfunc == -1)
                yyerror("O comando retorne so pode ser usado dentro de uma funcao");
            if (t != tabsimb[posfunc].tipo)
                yyerror("Tipo do retorne incompativel com o tipo da funcao");
            fprintf(yyout, "\tARZL\t%d\n", tabsimb[posfunc].end);
            if (contavar > 0)   // contavar = numero de variaveis locais
                fprintf(yyout, "\tDMEM\t%d\n", contavar);
            fprintf(yyout, "\tRTSP\t%d\n", tabsimb[posfunc].npar);
        }
    ;

expressao
    : expressao T_VEZES expressao
        { testatipo (INT, INT, INT); fprintf(yyout, "\tMULT\n"); }
    | expressao T_DIV expressao
        { testatipo (INT, INT, INT); fprintf(yyout, "\tDIVI\n"); }
    | expressao T_MAIS expressao
        { testatipo (INT, INT, INT); fprintf(yyout, "\tSOMA\n"); }
    | expressao T_MENOS expressao
        { testatipo (INT, INT, INT); fprintf(yyout, "\tSUBT\n"); }
    | expressao T_MAIOR expressao
        { testatipo (INT, INT, LOG); fprintf(yyout, "\tCMMA\n"); }
    | expressao T_MENOR expressao
        { testatipo (INT, INT, LOG); fprintf(yyout, "\tCMME\n"); }
    | expressao T_IGUAL expressao
        { testatipo (INT, INT, LOG); fprintf(yyout, "\tCMIG\n"); }
    | expressao T_E expressao
        { testatipo (LOG, LOG, LOG); fprintf(yyout, "\tCONJ\n"); }
    | expressao T_OU expressao
        { testatipo (LOG, LOG, LOG); fprintf(yyout, "\tDISJ\n"); }
    | termo
    ;

termo
    : T_IDENTIF
      {
        int pos = buscasimbolo(atomo);
        if (tabsimb[pos].cat == FUN)
            yyerror("Chamada de funcao sem o '(' colado no nome");
        if (tabsimb[pos].esc == 'G')
            fprintf(yyout, "\tCRVG\t%d\n", tabsimb[pos].end);
        else
            fprintf(yyout, "\tCRVL\t%d\n", tabsimb[pos].end);
        empilha(tabsimb[pos].tipo, 't');
      }
    | T_NUMERO
      {
        fprintf(yyout, "\tCRCT\t%s\n", atomo);
        empilha(INT, 't');
      }
    | T_V
      {
        fprintf(yyout, "\tCRCT\t1\n");
        empilha(LOG, 't');
      }
    | T_F
      {
        fprintf(yyout, "\tCRCT\t0\n");
        empilha(LOG, 't');
      }
    | T_NAO termo
      {
        int t = desempilha('t');
        if (t != LOG)
           yyerror("O operando do NAO tem que ser logico");
        empilha(LOG, 't');
        fprintf(yyout, "\tNEGA\n");
      }
    | T_ABRE expressao T_FECHA
    | chamada
    ;

/*---------------------------------------------------------------
 * Chamada de funcao: nome(arg1 arg2 ... argn)
 *   AMEM 1          reserva a posicao do valor de retorno
 *   <argumentos>    cada expressao deixa seu valor na pilha
 *   SVCP            salva o endereco de retorno
 *   DSVS Lx         desvia para o rotulo da funcao
 * Na pilha semantica ficam a posicao da funcao ('p') e quantos
 * argumentos ja foram passados ('n'). Como cada chamada empilha
 * os seus proprios valores, funcionam chamadas aninhadas, como
 * quadrado(quadrado(x)).
 *--------------------------------------------------------------*/
chamada
    : T_IDFUNC
        {
            int pos = buscasimbolo(atomo);
            if (tabsimb[pos].cat != FUN)
                yyerror("O identificador nao e uma funcao");
            fprintf(yyout, "\tAMEM\t1\n");
            empilha(pos, 'p');
            empilha(0, 'n');
        }
      lista_argumentos T_FECHA
        {
            int narg = desempilha('n');
            int pos = desempilha('p');
            if (narg != tabsimb[pos].npar)
                yyerror("Numero de argumentos diferente do numero de parametros");
            fprintf(yyout, "\tSVCP\n");
            fprintf(yyout, "\tDSVS\tL%d\n", tabsimb[pos].rot);
            empilha(tabsimb[pos].tipo, 't');
        }
    ;

lista_argumentos
    : /* vazio */
    | lista_argumentos expressao
        {
            int t = desempilha('t');
            int narg = desempilha('n');
            int pos = desempilha('p');
            if (narg == tabsimb[pos].npar)
                yyerror("Numero de argumentos maior que o numero de parametros");
            if (t != tabsimb[pos].par[narg])
                yyerror("Tipo do argumento incompativel com o tipo do parametro");
            empilha(pos, 'p');
            empilha(narg + 1, 'n');
        }
    ;

%%

void yyerror(const char *s)
{
    fprintf(stderr, "Erro na linha %d.\n", nlinha);
    fprintf(stderr, "  %s\n\n", s);
    exit(10);
}

int main(int argc, char *argv[]) {
    char nameIn[100], nameOut[100], *s;
    if (argc < 2) {
        printf("Uso:\n \t%s <nomeprog[.simples]>\n\n", argv[0]);
        exit(20);
    }
    s = strstr(argv[1], ".simples");
    if (s) {
        *s = 0;
    }
    strcpy(nameIn, argv[1]);
    strcpy(nameOut, argv[1]);
    strcat(nameOut, ".mvs");
    strcat(nameIn, ".simples");
    yyin = fopen(nameIn, "rt");
    if (yyin == NULL) {
        printf("Arquivo %s nao encontrado\n", nameIn);
        exit(30);
    }
    yyout = fopen(nameOut, "wt");
    int erro = yyparse();   // 0 = programa correto, 1 = erro de sintaxe
    fclose(yyin);
    fclose(yyout);
    return erro;
}
