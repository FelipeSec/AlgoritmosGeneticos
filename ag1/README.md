# Trabalho 1 de Algoritmos Genéticos

Este projeto implementa um **algoritmo genético simples** em Haskell para minimizar a função:

[
f(x) = -|x \cdot \sin(\sqrt{x})|
]

## Objetivo

Encontrar valores de `x` no intervalo ([0, 512]) que minimizem a função acima, utilizando técnicas inspiradas na evolução natural.

---

## Como funciona

O algoritmo segue os passos clássicos de um algoritmo genético:

1. **Inicialização**
   Gera uma população inicial aleatória de cromossomos binários.

2. **Avaliação**
   Cada indivíduo é decodificado para um valor real e avaliado pela função objetivo.

3. **Seleção**
   Seleção por torneio entre dois indivíduos.

4. **Cruzamento (Crossover)**
   Combinação de dois pais para gerar filhos.

5. **Mutação**
   Inversão aleatória de bits com uma certa probabilidade.

6. **Elitismo**
   O melhor indivíduo de cada geração é preservado.

7. **Iteração**
   O processo se repete por um número fixo de gerações.

---

## Parâmetros

* Tamanho da população: `50`
* Tamanho do cromossomo: `12 bits`
* Número de gerações: `70`
* Probabilidade de cruzamento (`pc`): `0.7`
* Probabilidade de mutação (`pm`): `0.10`

---

## Execução

Compile e execute o programa com:

```bash
ghc Main.hs -o ga
./ga
```

---

## Saída

O programa exibe:

* Evolução ao longo de algumas gerações
* Melhor valor encontrado em cada etapa
* Média da população
* Top 5 soluções da última geração
* Melhor solução global encontrada

Exemplo de saída:

```
Ger     Melhor        Média         x
----------------------------------------
0       -XX.XXXXX     -XX.XX       XXX.XX
...
```

---

## Representação

* Cada indivíduo é um vetor de bits (`[Bool]`)
* O cromossomo é convertido para um número real no intervalo `[0, 512]`
* A aptidão é calculada como:

```
aptidão = 1 / (1 + |f(x)|)
```

---

## Estrutura

* `Cromossomo`: lista de bits
* `Individuo`: cromossomo + aptidão
* Funções principais:

  * `decodificar`
  * `objetivo`
  * `selecionar`
  * `cruzar`
  * `mutar`
  * `passo`
  * `executar`

---
