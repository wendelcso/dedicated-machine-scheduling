# Introducao a Otimizacao (BCC342)
# Hoffmann, Neufeld e Buscher (2024), Journal of Scheduling.
# Modelo compacto MILP, Secao 3.2, equacoes (1) a (15).
# As equacoes (16)-(17) definem as variaveis z e x; nao sao restricoes adicionais.

# Dimensoes do problema
param n, integer, > 0;          # numero de pedidos
param m, integer, > 0;          # numero de maquinas dedicadas

set I := 1..n;                 # pedidos
set J := 1..m;                 # maquinas
set H := 1..n;                 # posicoes em cada maquina

# Dados de entrada
param p{I,J}, > 0;             # duracao da tarefa do pedido i na maquina j
param d{I}, >= 0;              # prazo de cada pedido
param M, > 0;                  # Big-M, calculado pelo Lema 5 do artigo

# Variaveis
var x{I,J,H}, binary;          # 1 se pedido i ocupa posicao h na maquina j
var z{I,J,H} >= 0;             # conclusao na posicao h, ou zero
var Cjob{I,J} >= 0;            # conclusao da tarefa (i,j)
var Corder{I} >= 0;            # conclusao do pedido i
var E{I,J} >= 0;               # antecipacao da tarefa (i,j)
var T{I} >= 0;                 # atraso do pedido i

# (1) Minimizar antecipacoes + m vezes o atraso de cada pedido
minimize FO:
    sum{i in I, j in J} E[i,j] + m * sum{i in I} T[i];

# (2) Cada tarefa aparece uma unica vez na maquina dedicada
s.t. R02_uma_posicao{i in I, j in J}:
    sum{h in H} x[i,j,h] = 1;

# (3) Cada posicao da maquina recebe um unico pedido
s.t. R03_um_pedido{j in J, h in H}:
    sum{i in I} x[i,j,h] = 1;

# (4) Inicio de uma tarefa >= termino da tarefa anterior na mesma maquina
s.t. R04_sequencia{j in J, h in H: h > 1}:
    sum{i in I} z[i,j,h-1]
    <= sum{i in I} (z[i,j,h] - p[i,j] * x[i,j,h]);

# (5) A primeira tarefa nao pode comecar antes do instante zero
s.t. R05_inicio{j in J}:
    0 <= sum{i in I} (z[i,j,1] - p[i,j] * x[i,j,1]);

# (6)-(7) Ligacao de z ao tempo de conclusao da tarefa
s.t. R06_ligacao_bigM{i in I, j in J, h in H}:
    Cjob[i,j] - M * (1 - x[i,j,h]) <= z[i,j,h];

s.t. R07_ligacao_soma{i in I, j in J}:
    sum{h in H} z[i,j,h] <= Cjob[i,j];

# (8) O pedido termina depois de todas as suas tarefas
s.t. R08_conclusao_pedido{i in I, j in J}:
    Cjob[i,j] <= Corder[i];

# (9) Atraso do pedido
s.t. R09_atraso{i in I}:
    Corder[i] - d[i] <= T[i];

# (10)-(11) Antecipacao ate o maior entre prazo e conclusao do pedido
s.t. R10_antecipacao_prazo{i in I, j in J}:
    d[i] - Cjob[i,j] <= E[i,j];

s.t. R11_antecipacao_pedido{i in I, j in J}:
    Corder[i] - Cjob[i,j] <= E[i,j];

# (12)-(15) Os dominios sao definidos nas declaracoes das variaveis.

solve;

printf "\n==== RESULTADO DA INSTANCIA ====\n";
printf "Funcao objetivo = %.4f\n", FO;
for {i in I} {
    printf "Pedido %d: prazo = %g, conclusao = %g, atraso = %g\n",
        i, d[i], Corder[i], T[i];
    for {j in J} {
        printf "  Maquina %d: conclusao = %g, antecipacao = %g\n",
            j, Cjob[i,j], E[i,j];
    }
}
for {j in J} {
    printf "Maquina %d (ordem de processamento):\n", j;
    for {h in H, i in I: x[i,j,h] > 0.5} {
        printf "  Posicao %d: pedido %d, inicio = %g, fim = %g\n",
            h, i, Cjob[i,j] - p[i,j], Cjob[i,j];
    }
}

end;
