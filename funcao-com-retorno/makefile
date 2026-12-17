#+-------------------------------------------------------------
#|            UNIFAL - Universidade Federal de Alfenas.
#|             BACHARELADO EM CIENCIA DA COMPUTACAO.
#| Trabalho..: Funcao com retorno
#| Disciplina: Teoria de Linguagens e Compiladores
#| Professor.: Luiz Eduardo da Silva
#| Alunos.....: Lucas Freire Mesquita e Otavio Augusto Miguel
#| Data......: 05/12/2026
#+-------------------------------------------------------------

simples : utils.c lexico.l sintatico.y;\
	flex -o lexico.c lexico.l;\
	bison -o sintatico.c sintatico.y -v -d;\
	gcc sintatico.c -o simples

limpa : ;\
	rm -f lexico.c sintatico.c sintatico.output *~ sintatico.h simples\
