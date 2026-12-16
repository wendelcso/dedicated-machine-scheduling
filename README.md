# Programação de Pedidos em Máquinas Dedicadas (MILP)

![Disciplina](https://img.shields.io/badge/Disciplina-BCC%20342-0F4C5C?style=flat-square)
![Linguagem](https://img.shields.io/badge/Linguagem-GNU%20MathProg-1B7F79?style=flat-square)
![Solver](https://img.shields.io/badge/Solver-GLPK%20%2F%20GUSEK-2D6A4F?style=flat-square)
![Referência](https://img.shields.io/badge/Refer%C3%AAncia-Journal%20of%20Scheduling%202024-1D3557?style=flat-square)

## Sobre o Projeto

Este repositório contém a implementação do modelo compacto de Programação Linear Inteira Mista (**MILP**), apresentado na Seção 3.2 (equações 1 a 15) do artigo de **Hoffmann, Neufeld e Buscher (2024)**, para o problema de *Customer Order Scheduling* em ambiente de máquinas dedicadas com minimização da antecipação (*earliness*) e do atraso (*tardiness*).

O trabalho foi desenvolvido para a disciplina **Introdução à Otimização (BCC 342)** e reúne o modelo em GNU MathProg (`.mod`), três instâncias originais (`.dat`) resolvidas via GLPK/GUSEK e os slides de apresentação com a formulação detalhada, gráficos de Gantt e análise dos resultados ótimos.

## Estrutura do Repositório

```text
.
├── 01_INSTANCIA_3_PEDIDOS/
│   ├── instancia_1.mod
│   └── instancia_1.dat
├── 02_INSTANCIA_4_PEDIDOS/
│   ├── instancia_2.mod
│   └── instancia_2.dat
├── 03_INSTANCIA_5_PEDIDOS/
│   ├── instancia_3.mod
│   └── instancia_3.dat
├── Apresentacao_BCC342_Overleaf.pdf
├── .gitignore
└── README.md
```

> **Nota:** Os três arquivos `.mod` compartilham exatamente o mesmo modelo matemático em GNU MathProg; apenas os dados de entrada nos arquivos `.dat` variam entre as instâncias.

## Formulação Matemática (Modelo Compacto MILP)

Cada cliente realiza um pedido composto por tarefas destinadas a cada uma das $m$ máquinas dedicadas. Cada máquina executa uma tarefa por vez e pode adotar uma sequência independente das demais.

### Conjuntos e Parâmetros

| Símbolo | Descrição |
| :--- | :--- |
| $I = \{1, \dots, n\}$ | Conjunto de pedidos de clientes |
| $J = \{1, \dots, m\}$ | Conjunto de máquinas dedicadas |
| $H = \{1, \dots, n\}$ | Conjunto de posições na sequência de cada máquina |
| $p_{ij} > 0$ | Tempo de processamento da tarefa do pedido $i$ na máquina $j$ |
| $d_i \ge 0$ | Prazo de conclusão (*due date*) do pedido $i$ |
| $M > 0$ | Constante Big-M de linearização |

### Variáveis de Decisão

| Variável | Domínio | Interpretação |
| :--- | :--- | :--- |
| $x_{ijh}$ | $\{0, 1\}$ | $1$ se a tarefa $(i, j)$ ocupa a posição $h$ na máquina $j$; $0$ caso contrário |
| $z_{ijh}$ | $\ge 0$ | Tempo de conclusão da tarefa $(i, j)$ na posição $h$, ou $0$ se $x_{ijh} = 0$ |
| $C_{ij}$ | $\ge 0$ | Tempo de conclusão da tarefa $(i, j)$ |
| $C_i$ | $\ge 0$ | Tempo de conclusão do pedido $i$ ($C_i = \max_{j \in J} \{C_{ij}\}$) |
| $E_{ij}$ | $\ge 0$ | Antecipação (*earliness*) da tarefa $(i, j)$ |
| $T_i$ | $\ge 0$ | Atraso (*tardiness*) do pedido $i$ |

### Função Objetivo — Equação (1)

$$\min Z = \sum_{i=1}^{n} \left( \sum_{j=1}^{m} E_{ij} + m T_i \right)$$

A função objetivo equilibra a soma das antecipações de todas as tarefas (tempo de espera/estoque antes da expedição do pedido) e o atraso de cada pedido multiplicado pelo número de máquinas $m$.

### Restrições — Equações (2) a (15)

- **Atribuição às posições (2)–(3):** Cada tarefa ocupa exatamente uma posição em sua máquina ($\sum_{h \in H} x_{ijh} = 1$) e cada posição recebe exatamente uma tarefa ($\sum_{i \in I} x_{ijh} = 1$), formando uma permutação completa por máquina.
- **Sequenciamento sem sobreposição (4)–(5):** O início de uma tarefa em uma máquina não antecede o término da tarefa anterior na mesma máquina (Eq. 4), e a primeira tarefa inicia no instante zero ou após (Eq. 5), permitindo intervalos ociosos.
- **Linearização Big-M (6)–(7):** Conecta as variáveis $x_{ijh}$ e $C_{ij}$ à variável auxiliar $z_{ijh}$, garantindo $z_{ijh} = C_{ij}$ quando $x_{ijh} = 1$ e $z_{ijh} = 0$ quando $x_{ijh} = 0$.
- **Conclusão do pedido (8):** O pedido só termina após a conclusão de todas as suas tarefas ($C_{ij} \le C_i, \;\forall i \in I, j \in J$).
- **Atraso do pedido (9):** Registra o atraso em relação ao prazo ($C_i - d_i \le T_i$).
- **Antecipação das tarefas (10)–(11):** Mede a antecipação em relação ao maior valor entre o prazo do pedido e sua conclusão real, isto é, $E_{ij} = \max\{d_i, C_i\} - C_{ij}$, por meio de $d_i - C_{ij} \le E_{ij}$ e $C_i - C_{ij} \le E_{ij}$.
- **Domínios das variáveis (12)–(15):** Não negatividade de $E_{ij}, T_i, z_{ijh}, C_{ij}, C_i$ e integralidade binária de $x_{ijh}$.

### Constante Big-M — Lema 5

O valor de $M$ é calculado diretamente a partir dos dados da instância segundo o Lema 5 do artigo:

$$M = \sum_{i=1}^{n} \max_{1 \le j \le m} \{p_{ij}\} + \max_{1 \le i \le n} \{d_i\}$$

## Instâncias e Resultados Ótimos

As três instâncias foram criadas especificamente para o trabalho (unidade de tempo em horas, com $m = 2$ máquinas) e resolvidas de forma exata no GUSEK/GLPK ($Z = \sum E_{ij} + 2 \sum T_i$):

| Instância | Pasta | $n$ | $m$ | $M$ | $\sum E_{ij}$ | $\sum T_i$ | $Z^*$ | Sequências Ótimas e Observações |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **Instância 1** | [`01_INSTANCIA_3_PEDIDOS`](01_INSTANCIA_3_PEDIDOS/) | 3 | 2 | 22 | 3 | 0 | **3** | M1 e M2: `P1 → P2 → P3`. Todos os pedidos no prazo; ociosidade inicial de 2h. |
| **Instância 2** | [`02_INSTANCIA_4_PEDIDOS`](02_INSTANCIA_4_PEDIDOS/) | 4 | 2 | 31 | 8 | 1 | **10** | M1: `P4 → P3 → P2 → P1`; M2: `P3 → P4 → P2 → P1`. Sequências distintas; atraso de 1h em `P1`. |
| **Instância 3** | [`03_INSTANCIA_5_PEDIDOS`](03_INSTANCIA_5_PEDIDOS/) | 5 | 2 | 45 | 15 | 7 | **29** | M1: `P5 → P2 → P1 → P3 → P4`; M2: `P2 → P1 → P5 → P3 → P4`. Atrasos em `P3` (3h) e `P4` (4h), além de intervalos ociosos. |

Mais detalhes visuais (tabelas de dados, formulação passo a passo e gráficos de Gantt) estão disponíveis em [`Apresentacao_BCC342_Overleaf.pdf`](Apresentacao_BCC342_Overleaf.pdf).

## Como Executar

### Via GUSEK (Windows)

1. Abra o **GUSEK** e carregue o arquivo `.mod` da instância desejada (por exemplo, `01_INSTANCIA_3_PEDIDOS/instancia_1.mod`).
2. No menu superior, marque **`Tools` → `Use External .dat file`** (e selecione o arquivo `.dat` correspondente da mesma pasta, caso não esteja vinculado automaticamente).
3. Execute a otimização pelo menu **`Tools` → `Go`** (ou pressione `F5`).

### Via GLPK (Linha de Comando)

Com o `glpsol` (GLPK) instalado no sistema, execute os comandos abaixo a partir da raiz do repositório:

```bash
# Instância 1 (3 pedidos, 2 máquinas)
glpsol -m 01_INSTANCIA_3_PEDIDOS/instancia_1.mod -d 01_INSTANCIA_3_PEDIDOS/instancia_1.dat

# Instância 2 (4 pedidos, 2 máquinas)
glpsol -m 02_INSTANCIA_4_PEDIDOS/instancia_2.mod -d 02_INSTANCIA_4_PEDIDOS/instancia_2.dat

# Instância 3 (5 pedidos, 2 máquinas)
glpsol -m 03_INSTANCIA_5_PEDIDOS/instancia_3.mod -d 03_INSTANCIA_5_PEDIDOS/instancia_3.dat
```

## Referência Bibliográfica

HOFFMANN, Julius; NEUFELD, Janis S.; BUSCHER, Udo. **Minimizing the earliness–tardiness for the customer order scheduling problem in a dedicated machine environment**. *Journal of Scheduling*, v. 27, p. 525–543, 2024. DOI: [10.1007/s10951-024-00814-z](https://doi.org/10.1007/s10951-024-00814-z).
