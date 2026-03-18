# 🖥️ Programas em Assembly MIPS

![Assembly](https://img.shields.io/badge/Assembly-MIPS-red?style=for-the-badge)
![Simulator](https://img.shields.io/badge/Simulador-MARS%2FSPIM-blue?style=for-the-badge)
![Status](https://img.shields.io/badge/Status-Concluído-brightgreen?style=for-the-badge)

> Coleção de programas implementados em **Assembly MIPS32**, desenvolvidos como trabalho prático da disciplina de Arquitetura e Organização de Computadores. Os programas abordam algoritmos clássicos, manipulação de matrizes e otimização de acesso à memória.

---

## 📋 Índice

- [Sobre o Projeto](#-sobre-o-projeto)
- [Programas Implementados](#-programas-implementados)
- [Pré-requisitos](#-pré-requisitos)
- [Como Executar](#-como-executar)
- [Estrutura do Projeto](#-estrutura-do-projeto)
- [Autor](#-autor)

---

## 📖 Sobre o Projeto

Este repositório reúne implementações em Assembly MIPS32 de algoritmos e problemas clássicos da computação. Os programas exploram conceitos fundamentais de arquitetura de computadores como gerenciamento de pilha, chamadas recursivas, endereçamento de memória, operações com ponto flutuante e otimização de cache via técnica de **tiling**.

---

## 🗂️ Programas Implementados

### 1. 🗼 Torres de Hanói — `hanoi.asm`
Solução recursiva do problema clássico das Torres de Hanói. O programa solicita o número de discos ao usuário e exibe cada movimento no terminal.

- Uso da pilha (`$sp`) para salvar/restaurar registradores em chamadas recursivas
- Parâmetros passados via `$a0–$a3`
- Saída textual com syscalls MIPS

---

### 2. 🧬 Jogo da Vida de Conway — `jogodavida.asm`
Simulação do autômato celular de Conway em uma grade **8×8**, inicializada com um **Glider** (nave espacial). Executa 20 gerações com animação no console.

- Duplo buffer (matriz atual `tab` + buffer `buf`) para calcular a próxima geração
- Percorre todos os 8 vizinhos de cada célula com laços aninhados
- Pausa de 500ms entre gerações via syscall 32
- Células vivas exibidas como `O`, mortas como `.`

**Regras implementadas:**
| Condição | Resultado |
|---|---|
| Célula viva com 2 ou 3 vizinhos | Permanece viva |
| Célula morta com exatamente 3 vizinhos | Revive |
| Qualquer outro caso | Morre ou permanece morta |

---

### 3. ✖️ Multiplicação de Matrizes Tradicional — `multmat-trad.asm`
Multiplicação de matrizes quadradas **512×512** de ponto flutuante com o algoritmo clássico de 3 laços aninhados (`i`, `j`, `k`).

- Matrizes de precisão simples (float, 4 bytes por elemento)
- Endereçamento manual via `mul`, `add`, `sll`
- Operações com registradores de ponto flutuante (`$f0–$f3`, `lwc1`, `swc1`, `mul.s`, `add.s`)

---

### 4. 🧩 Multiplicação de Matrizes com Tiling — `multmat-tile.asm`
Multiplicação das mesmas matrizes **512×512** utilizando a técnica de **blocos (tiling)** com tamanho de bloco `B = 32`, visando melhorar o aproveitamento do cache.

- 6 laços aninhados (blocos externos + iteração interna por bloco)
- Melhora a localidade espacial e temporal de acesso à memória
- Mesma precisão e endereçamento do algoritmo tradicional, com ordem de acesso otimizada

---

### 5. ⚡ QuickSort — `quicksort.asm`
Ordenação de um array de **8.192 inteiros** gerados aleatoriamente usando o algoritmo QuickSort com pivô central.

- Array inicializado com valores aleatórios via syscall 42 (0 a 9999)
- Particionamento com dois ponteiros (`i` e `j`) convergindo ao centro
- Chamadas recursivas com gerenciamento completo da pilha (prólogo e epílogo)
- Pivô calculado como `array[(low + high) / 2]`

---

### 6. 📐 Interseção de Retângulos — `retangulos.asm`
Calcula a interseção entre dois retângulos definidos por suas coordenadas `(x1, y1, x2, y2)`. Exibe o retângulo resultante ou uma mensagem caso não haja sobreposição.

- Lê 8 inteiros via syscall (coordenadas dos dois retângulos)
- Calcula os limites da interseção com comparações e desvios condicionais
- Exibe o resultado ou a mensagem `"nao ha intersecao"`

---

## ⚙️ Pré-requisitos

- Simulador **MARS** (Missouri Academic RISC Simulator) — recomendado
  - Download: [courses.missouristate.edu/KenVollmar/MARS](http://courses.missouristate.edu/KenVollmar/MARS/)
- Ou **SPIM** como alternativa

---

## 🚀 Como Executar

**No MARS (interface gráfica):**
1. Abra o MARS
2. Vá em `File → Open` e selecione o arquivo `.asm` desejado
3. Clique em `Run → Assemble` (F3)
4. Clique em `Run → Go` (F5) para executar

**No MARS (linha de comando):**
```bash
java -jar Mars.jar <arquivo>.asm
```

> ⚠️ Os programas `multmat-trad.asm` e `multmat-tile.asm` alocam ~3 MB de memória. Certifique-se de que o simulador tem heap suficiente configurado.

---

## 📁 Estrutura do Projeto

```
📦 assembly-mips-aoc
 ┣ 📄 hanoi.asm          # Torres de Hanói recursivo
 ┣ 📄 jogodavida.asm     # Jogo da Vida de Conway (8x8, 20 gerações)
 ┣ 📄 multmat-trad.asm   # Multiplicação de matrizes 512x512 tradicional
 ┣ 📄 multmat-tile.asm   # Multiplicação de matrizes 512x512 com tiling (B=32)
 ┣ 📄 quicksort.asm      # QuickSort em array de 8192 inteiros
 ┣ 📄 retangulos.asm     # Interseção de dois retângulos
 ┗ 📄 Memorial Descritivo - Arquitetura e Organização de Computadores.pdf
                         # Relatório com explicação teórica de cada programa:
                         # decisões de projeto, análise de desempenho do tiling
                         # vs tradicional e discussão sobre uso de registradores
```

---

## 👤 Autor

**Cauê F. Abreu**

[![GitHub](https://img.shields.io/badge/GitHub-CaueFAbreu-181717?style=flat&logo=github)](https://github.com/CaueFAbreu)

---

<p align="center">Feito com ☕ e Assembly MIPS</p>
