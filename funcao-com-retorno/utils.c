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
 * Estruturas de apoio a analise semantica:
 * pilha semantica e tabela de simbolos.
 *--------------------------------------------------------------*/
#include <stdio.h>

extern FILE *stderr;
extern int nlinha;

void yyerror(const char *);

// Tipos das variaveis, parametros e funcoes
enum
{
    INT = 10,
    LOG = 20
};

// Categorias dos identificadores na tabela de simbolos
enum
{
    VAR = 1,    // variavel (global ou local)
    PAR = 2,    // parametro de funcao
    FUN = 3     // funcao
};

/*-----------------------------------
 * Estrutura da Pilha Semantica
 * tipo do elemento empilhado:
 *   't' = tipo de expressao       'r' = rotulo
 *   'c' = contador de variaveis   'p' = posicao na tabela
 *   'n' = numero de argumentos ja passados numa chamada
 *-----------------------------------*/
#define TAMPILHA 100
struct
{
    int valor;
    char tipo;
} Pilha[TAMPILHA];

int topo = -1;

void empilha(int valor, char tipo)
{
    if (topo == TAMPILHA - 1)
        yyerror("Pilha Cheia");
    Pilha[++topo].valor = valor;
    Pilha[topo].tipo = tipo;
}

int desempilha(char tipo)
{
    if (topo == -1)
        yyerror("Pilha Vazia");
    if (Pilha[topo].tipo != tipo)
        yyerror("Tipo diferente no desempilha");
    return Pilha[topo--].valor;
}

void testatipo(int tipo1, int tipo2, int ret)
{
    int t2 = desempilha('t');
    int t1 = desempilha('t');

    if (t1 != tipo1 || t2 != tipo2)
        yyerror("Incompatibilidade de tipo!");

    empilha(ret, 't');
}

void mostrapilha()
{
    printf("Pilha = [");
    for (int i = topo; i >= 0; i--)
        printf("(%d,%c) ", Pilha[i].valor, Pilha[i].tipo);
    printf("]\n");
}

/*-----------------------------------
 * Estrutura da Tabela de Simbolos
 *-----------------------------------*/

#define TAMTAB 100
#define MAXPAR 20
typedef struct
{
    char nome[30];
    int tipo;          // INT ou LOG (na funcao: tipo do valor retornado)
    int end;           // endereco (na funcao: posicao do valor de retorno)
    char esc;          // escopo: 'G' = global, 'L' = local
    int cat;           // categoria: VAR, PAR ou FUN
    int rot;           // rotulo de entrada da funcao (L1, L2, ...)
    int npar;          // numero de parametros da funcao
    int par[MAXPAR];   // tipos dos parametros da funcao, em ordem
} tiptab;

tiptab elemtab, tabsimb[TAMTAB];
int topotab = -1;

void inseresimbolo(tiptab elem)
{
    int i;
    if (topotab == TAMTAB - 1)
        yyerror("Tabela de simbolos cheia");
    // procura duplicado somente no mesmo escopo (do topo para baixo)
    for (i = topotab; i >= 0 && tabsimb[i].esc == elem.esc; i--)
        if (strcmp(elem.nome, tabsimb[i].nome) == 0)
            yyerror("Identificador duplicado");
    tabsimb[++topotab] = elem;
}

int buscasimbolo(char *nome)
{
    int i;
    // busca do topo para baixo: um local "esconde" um global de mesmo nome
    for (i = topotab; i >= 0 && strcmp(nome, tabsimb[i].nome) != 0; i--)
        ;
    if (i == -1)
    {
        yyerror("Identificador nao encontrado");
    }
    return i;
}

/*---------------------------------------------------------------
 * Calcula os enderecos dos parametros da funcao que esta na
 * posicao pos da tabela. So da para calcular depois do ')',
 * quando ja se sabe o numero de parametros n.
 * Registro de ativacao na MVS (enderecos relativos a d):
 *     d-(n+3)       : valor de retorno   (AMEM 1 do chamador)
 *     d-(n+2)...d-3 : parametros 1..n    (argumentos empilhados)
 *     d-2           : endereco de retorno (SVCP)
 *     d-1           : d anterior          (ENSP)
 *     d, d+1, ...   : variaveis locais    (AMEM do ENSP)
 *--------------------------------------------------------------*/
void ajustaparametros(int pos)
{
    int n = tabsimb[pos].npar;
    for (int i = 1; i <= n; i++)
        tabsimb[pos + i].end = -(n + 3) + i;
    tabsimb[pos].end = -(n + 3);
}

// No fimfn: retira da tabela os parametros e variaveis locais
void removelocais()
{
    while (topotab >= 0 && tabsimb[topotab].esc == 'L')
        topotab--;
}

void mostratabela()
{
    printf("  # %10s tip  end esc cat rot npar lpar\n", "nome");
    for (int i = 0; i <= topotab; i++)
    {
        printf("%3d %10s %3s %4d   %c %3s", i, tabsimb[i].nome,
               tabsimb[i].tipo == INT ? "int" : "log",
               tabsimb[i].end, tabsimb[i].esc,
               tabsimb[i].cat == VAR ? "var" : tabsimb[i].cat == PAR ? "par" : "fun");
        if (tabsimb[i].cat == FUN)
        {
            printf("  L%d %4d  (", tabsimb[i].rot, tabsimb[i].npar);
            for (int j = 0; j < tabsimb[i].npar; j++)
                printf(" %s", tabsimb[i].par[j] == INT ? "int" : "log");
            printf(" )");
        }
        printf("\n");
    }
    printf("\n");
}
