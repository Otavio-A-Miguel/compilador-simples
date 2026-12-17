#!/usr/bin/env bash
# Compila os exemplos com os dois compiladores, executa o codigo gerado
# na MVS e confere a saida. Para os exemplos de funcao, confere tambem
# se a traducao e identica a do enunciado (exemplos/esperado/*.mvs).
# Uso: ./testes.sh   (ou: make teste)

cd "$(dirname "$0")"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
falhas=0

# executa <compilador> <exemplo.simples> "<entrada>" "<saida esperada>" [traducao esperada]
executa() {
    local comp=$1 fonte=$2 entrada=$3 esperado=$4 traducao=$5
    local nome
    nome=$(basename "$fonte" .simples)
    cp "$fonte" "$TMP/$nome.simples"
    if ! "$comp" "$TMP/$nome" > /dev/null 2> "$TMP/erro"; then
        echo "FALHOU  $fonte (erro de compilacao)"; cat "$TMP/erro"
        falhas=$((falhas + 1)); return
    fi
    if [ -n "$traducao" ] && ! diff -q "$traducao" "$TMP/$nome.mvs" > /dev/null; then
        echo "FALHOU  $fonte (traducao diferente de $traducao)"
        diff "$traducao" "$TMP/$nome.mvs" | head -20
        falhas=$((falhas + 1)); return
    fi
    local saida
    saida=$(printf '%s\n' $entrada | ./mvs/mvs "$TMP/$nome" | grep -o 'Saida = -\?[0-9]*' | awk '{print $3}' | xargs)
    if [ "$saida" = "$esperado" ]; then
        echo "ok      $fonte  (entrada: ${entrada:--}  saida: $saida)"
    else
        echo "FALHOU  $fonte  (entrada: ${entrada:--}  esperava: $esperado  obteve: $saida)"
        falhas=$((falhas + 1))
    fi
}

echo "== Compilador base (compilador-base/simples)"
B=compilador-base
executa $B/simples $B/exemplos/soma.simples   "5"     "15"
executa $B/simples $B/exemplos/teste.simples  "3 7"   "7"
executa $B/simples $B/exemplos/mdc.simples    "12 18" "6"
executa $B/simples $B/exemplos/repete.simples "3"     "1 2 3"

echo
echo "== Funcao com retorno (funcao-com-retorno/simples)"
F=funcao-com-retorno
executa $F/simples $F/exemplos/teste1.simples ""    "20"  $F/exemplos/esperado/teste1.mvs
executa $F/simples $F/exemplos/teste2.simples "3 7" "7"   $F/exemplos/esperado/teste2.mvs
executa $F/simples $F/exemplos/teste3.simples "3"   "81"  $F/exemplos/esperado/teste3.mvs
executa $F/simples $F/exemplos/teste4.simples "5"   "120" $F/exemplos/esperado/teste4.mvs

echo
if [ $falhas -eq 0 ]; then
    echo "Todos os testes passaram."
else
    echo "$falhas teste(s) falharam."
    exit 1
fi
