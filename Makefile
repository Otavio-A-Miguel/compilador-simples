# Makefile principal: compila os dois compiladores e a MVS.
#   make         -> compila tudo
#   make teste   -> compila tudo e roda os exemplos (./testes.sh)
#   make limpa   -> apaga os arquivos gerados

.PHONY: all base funcao teste limpa

all: base funcao mvs/mvs

base:
	$(MAKE) -C compilador-base

funcao:
	$(MAKE) -C funcao-com-retorno

mvs/mvs: mvs/mvs.c
	gcc mvs/mvs.c -o mvs/mvs

teste: all
	./testes.sh

limpa:
	$(MAKE) -C compilador-base limpa
	$(MAKE) -C funcao-com-retorno limpa
	rm -f mvs/mvs
