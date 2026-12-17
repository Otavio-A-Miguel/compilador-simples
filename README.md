# Compilador da linguagem Simples

Compilador para a **linguagem Simples**, uma linguagem didática com palavras-chave em português, escrito em C com **Flex** (análise léxica) e **Bison** (análise sintática e semântica). O compilador traduz programas `.simples` para o código da **MVS (Máquina Virtual Simples)**, que é executado pelo simulador incluído no repositório.

Projeto da disciplina **Teoria de Linguagens e Compiladores** do curso de Ciência da Computação da **UNIFAL-MG** (Universidade Federal de Alfenas), ministrada pelo Prof. Luiz Eduardo da Silva.

O repositório traz duas versões do compilador:

| Pasta | O que é |
|---|---|
| [`compilador-base/`](compilador-base) | Compilador da linguagem Simples desenvolvido ao longo da disciplina: variáveis `inteiro` e `logico`, `leia`, `escreva`, `se`/`senao`, `enquanto`, expressões aritméticas, relacionais e lógicas, com verificação de tipos. |
| [`funcao-com-retorno/`](funcao-com-retorno) | **Trabalho final:** extensão do compilador base com **funções no estilo C**, com parâmetros por valor e o comando `retorne`, que pode aparecer em vários pontos da função. |

## Estrutura do repositório

```
.
├── compilador-base/          compilador da linguagem Simples (versão base)
│   ├── lexico.l              analisador léxico (Flex)
│   ├── sintatico.y           analisador sintático + ações semânticas e geração de código (Bison)
│   ├── utils.c               pilha semântica e tabela de símbolos
│   ├── makefile
│   └── exemplos/             programas .simples de exemplo
├── funcao-com-retorno/       trabalho final: funções com retorno
│   ├── lexico.l
│   ├── sintatico.y
│   ├── utils.c
│   ├── makefile
│   └── exemplos/             os 4 exemplos do enunciado
│       └── esperado/         tradução MVS esperada de cada exemplo
├── mvs/
│   └── mvs.c                 simulador da Máquina Virtual Simples
├── docs/                     enunciado do trabalho e material de estudo (PDF e HTML)
├── Makefile                  compila tudo (make), roda os testes (make teste), limpa (make limpa)
└── testes.sh                 script de testes
```

## Requisitos

- `gcc` e `make`
- `flex`
- `bison` **3.6 ou mais novo** (o compilador base usa `%define parse.error custom`)

No Ubuntu, Debian ou WSL:

```bash
sudo apt install build-essential flex bison
```

No macOS, o `bison` que vem com o sistema é antigo demais. Instale pelo Homebrew e coloque-o no `PATH`:

```bash
brew install flex bison
export PATH="$(brew --prefix bison)/bin:$PATH"
```

## Como compilar

Na raiz do repositório:

```bash
make
```

Isso gera três executáveis:

- `compilador-base/simples`: o compilador base
- `funcao-com-retorno/simples`: o compilador com funções
- `mvs/mvs`: o simulador da MVS

Cada compilador também pode ser compilado sozinho, dentro da sua pasta, com `make` (e limpo com `make limpa`). O makefile de cada pasta executa:

```bash
flex -o lexico.c lexico.l
bison -o sintatico.c sintatico.y -v -d
gcc sintatico.c -o simples
```

O `lexico.c` e o `utils.c` entram no `sintatico.c` por `#include`, por isso só o `sintatico.c` é passado ao `gcc`.

## Como usar

1. Compile um programa `.simples`. O compilador gera um arquivo `.mvs` com o mesmo nome:

   ```bash
   ./funcao-com-retorno/simples funcao-com-retorno/exemplos/teste4
   # gera funcao-com-retorno/exemplos/teste4.mvs
   ```

2. Execute o `.mvs` na MVS. Cada `leia` mostra um `?` e espera um número:

   ```bash
   ./mvs/mvs funcao-com-retorno/exemplos/teste4
   ```

   ```
   ? 5
   Saida = 120
   ```

Opções da MVS, passadas depois do nome do arquivo:

- `+m` mostra o código carregado antes de executar
- `+d` executa passo a passo: mostra a memória e a instrução atual, e espera você digitar `.` e ENTER para seguir

```bash
./mvs/mvs funcao-com-retorno/exemplos/teste4 +m
```

## Testes

```bash
make teste
```

O script [`testes.sh`](testes.sh) compila cada exemplo, executa o código gerado na MVS com uma entrada conhecida e confere o resultado. Para os quatro exemplos do trabalho, ele também confere se o código MVS gerado é **idêntico** à tradução esperada do enunciado (`funcao-com-retorno/exemplos/esperado/`).

```
== Compilador base (compilador-base/simples)
ok      compilador-base/exemplos/soma.simples  (entrada: 5  saida: 15)
ok      compilador-base/exemplos/teste.simples  (entrada: 3 7  saida: 7)
ok      compilador-base/exemplos/mdc.simples  (entrada: 12 18  saida: 6)
ok      compilador-base/exemplos/repete.simples  (entrada: 3  saida: 1 2 3)

== Funcao com retorno (funcao-com-retorno/simples)
ok      funcao-com-retorno/exemplos/teste1.simples  (entrada: -  saida: 20)
ok      funcao-com-retorno/exemplos/teste2.simples  (entrada: 3 7  saida: 7)
ok      funcao-com-retorno/exemplos/teste3.simples  (entrada: 3  saida: 81)
ok      funcao-com-retorno/exemplos/teste4.simples  (entrada: 5  saida: 120)

Todos os testes passaram.
```

## A linguagem Simples

Exemplo (escrito para a versão com funções, que usa os operadores lógicos em minúsculas):

```
programa mdc
    inteiro a b
inicio
    leia a
    leia b
    enquanto nao (a = b) faca
        se a > b
            entao a <- a - b
            senao b <- b - a
        fimse
    fimenquanto
    escreva a
fimprograma
```

| Elemento | Sintaxe |
|---|---|
| Tipos | `inteiro`, `logico` (constantes `V` e `F`) |
| Entrada e saída | `leia x`, `escreva expressao` |
| Atribuição | `x <- expressao` |
| Seleção | `se cond entao ... senao ... fimse` |
| Repetição | `enquanto cond faca ... fimenquanto` |
| Aritméticos | `+`, `-`, `*`, `div` |
| Relacionais | `>`, `<`, `=` |
| Lógicos | `e`, `ou`, `nao` (no compilador base: `E`, `OU`, `NAO`) |
| Comentários | `// linha` e `/* bloco */` (só na versão com funções) |

## Funções com retorno (trabalho final)

A versão em `funcao-com-retorno/` aceita funções declaradas entre as variáveis globais e o `inicio` do programa principal:

```
programa teste4
inteiro x
fn inteiro fatorial(inteiro a)
inicio
   se a > 0
      entao retorne a * fatorial(a - 1)
      senao retorne 1
   fimse
fimfn
inicio
   leia x
   escreva fatorial(x)
fimprograma
```

- A função é declarada com `fn tipo nome( parâmetros ) ... fimfn` e pode ter variáveis locais próprias.
- `retorne expressao` encerra a função com o valor da expressão e pode aparecer em vários pontos. Só é aceito dentro de uma função.
- Os parâmetros são passados por valor. Funções recursivas e chamadas aninhadas, como `quadrado(quadrado(x))`, funcionam.
- O nome da função vem colado no `(`, na declaração e na chamada. É assim que o léxico distingue uma chamada de função (`T_IDFUNC`) de uma variável.
- O compilador verifica o tipo do valor retornado, o número de argumentos e o tipo de cada argumento. Exemplo de erro:

  ```
  Erro na linha 9.
    Numero de argumentos maior que o numero de parametros
  ```

### Código gerado

O código das funções fica entre um `DSVS L0` e o rótulo `L0`, para que a execução pule direto ao programa principal. Uma chamada reserva espaço para o valor de retorno (`AMEM 1`), empilha os argumentos, salva o endereço de retorno (`SVCP`) e desvia para o rótulo da função (`DSVS Lx`). A função começa com `ENSP` e termina em cada `retorne` com `ARZL` (guarda o valor de retorno), `DMEM` (libera as variáveis locais, se houver) e `RTSP n` (volta, retirando os `n` parâmetros).

Registro de ativação na MVS, com endereços relativos ao registrador `d` da função (`n` = número de parâmetros):

| Endereço | Conteúdo |
|---|---|
| `d-(n+3)` | valor de retorno (`AMEM 1` de quem chamou) |
| `d-(n+2)` ... `d-3` | parâmetros 1 a `n` |
| `d-2` | endereço de retorno (`SVCP`) |
| `d-1` | valor anterior de `d` (`ENSP`) |
| `d`, `d+1`, ... | variáveis locais |

Por exemplo, `escreva maior(10 20)` (exemplo 1 do enunciado) gera:

```
	INPP
	DSVS	L0
L1	ENSP
	CRVL	-4
	CRVL	-3
	CMMA
	DSVF	L2
	CRVL	-4
	ARZL	-5
	RTSP	2
	DSVS	L3
L2	NADA
	CRVL	-3
	ARZL	-5
	RTSP	2
L3	NADA
L0	NADA
	AMEM	1
	CRCT	10
	CRCT	20
	SVCP
	DSVS	L1
	ESCR
	FIMP
```

## Documentação

A pasta [`docs/`](docs) tem o enunciado do trabalho e material de estudo sobre o compilador:

- [`enunciado.pdf`](docs/enunciado.pdf): enunciado do trabalho "Função com retorno", com os 4 exemplos e as traduções esperadas
- [`fluxograma-compilador.pdf`](docs/fluxograma-compilador.pdf): como o compilador funciona do começo ao fim, numa passada só
- [`funcoes-adicionadas-compilador.pdf`](docs/funcoes-adicionadas-compilador.pdf): cada função, regra e token novo da versão com funções, comparada com a versão base
- [`resumo-funcoes-compilador.pdf`](docs/resumo-funcoes-compilador.pdf): resumo do que foi adicionado para aceitar funções, seguindo um exemplo do começo ao fim
- [`html/`](docs/html): as mesmas explicações em HTML, incluindo um fluxograma passo a passo das funções

## Autores

- Lucas Freire Mesquita
- Otavio Augusto Miguel

## Créditos

- O simulador da MVS (`mvs/mvs.c`) e o enunciado do trabalho são do Prof. Luiz Eduardo da Silva (UNIFAL-MG).
- O compilador base foi desenvolvido ao longo das aulas da disciplina e serviu de ponto de partida para o trabalho.
