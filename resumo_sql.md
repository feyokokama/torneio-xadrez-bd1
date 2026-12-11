# Projeto de Banco de Dados --- Torneio de Xadrez

## 1. Enunciado e regras principais

O clube de xadrez Gênios Nerds da EACH-USP organizará campeonatos
mundiais em São Paulo. O banco de dados deve controlar participantes,
países, campeonatos, hospedagens, jogos, salões e movimentos.

As regras consideradas no projeto são:

-   Cada participante possui número de associado, nome, endereço,
    telefone e histórico de participação em campeonatos como jogador ou
    árbitro.
-   Jogadores possuem nível de 1 a 10.
-   Um árbitro pode ter sido jogador em outro campeonato, mas não pode
    atuar como jogador e árbitro no mesmo campeonato.
-   Cada participante é enviado por um único país. Um país pode não
    enviar participantes.
-   Cada jogo possui dois jogadores, um árbitro, uma data e um salão.
-   O árbitro não pode apitar uma partida que tenha jogador enviado pelo
    mesmo país que ele.
-   Todo participante deve jogar pelo menos uma partida.
-   Participantes podem se hospedar em hotéis diferentes e em períodos
    distintos.
-   Cada hotel possui salões. Um salão tem capacidade e pode oferecer
    vários meios de transmissão.
-   Cada jogo registra a quantidade de entradas vendidas.
-   Os movimentos são numerados dentro de cada jogo e possuem uma jogada
    e um comentário.

## 2. Decisões de modelagem

### 2.1 Participantes, jogadores e árbitros

Foi criada a tabela `PARTICIPANTE` para armazenar os dados comuns. As
tabelas `JOGADOR` e `ARBITRO` representam os papéis específicos.

A tabela `ARBITRO` foi mantida mesmo sem atributos próprios além da
identificação. Com isso, a chave estrangeira de `JOGO` garante que o
árbitro indicado esteja cadastrado como árbitro, e não apenas como
participante ou jogador.

O histórico de papéis em campeonatos é armazenado em
`PARTICIPANTE_CAMPEONATO`, relacionada às tabelas `PARTICIPANTE` e
`CAMPEONATO`. A chave primária é composta por `NumAssoc`, `NomeCamp` e
`TipoParticip`. O campo `TipoParticip` aceita apenas `Jogador` ou
`Arbitro`. Essa estrutura permite registrar que uma pessoa foi jogador
em um campeonato e árbitro em outro.

### 2.2 Países

A tabela `PAIS` armazena o número, o nome e a quantidade de clubes. O
país de cada participante é indicado por `CodPais`, chave estrangeira em
`PARTICIPANTE`.

### 2.3 Hospedagem

A tabela `HOTEL_ACOMODA_PARTICIPANTE` registra o participante, o hotel,
a data de entrada e a data de saída.

`DataEntrada` faz parte da chave primária porque o mesmo participante
pode se hospedar mais de uma vez no mesmo hotel, em períodos diferentes.
Também há uma validação para impedir que a data de saída seja anterior à
entrada.

### 2.4 Hotéis, salões e meios

`HOTEL` armazena os dados dos hotéis. `SALAO` identifica os salões e
registra sua capacidade e o hotel ao qual pertencem.

A tabela `MEDIOSAL` representa os meios disponíveis em cada salão. Ela
separa o atributo multivalorado em registros próprios, permitindo
cadastrar vários meios para um mesmo salão.

### 2.5 Jogos e jogadores

A tabela `JOGO` registra o código, o salão, o árbitro, o campeonato, a
data e a quantidade de entradas vendidas.

A data foi dividida em `Ano`, `Mes` e `Dia`, com validação dos dias de
cada mês e dos anos bissextos. A restrição
`UNIQUE (CodSal, Ano, Mes, Dia)` impede mais de um jogo no mesmo salão e
dia.

A tabela `JOGADOR_JOGA_JOGO` registra os jogadores de cada partida e a
cor utilizada. A chave primária composta impede que o mesmo jogador seja
cadastrado duas vezes na mesma partida. A restrição
`UNIQUE (CodJogo, Cor)` e a validação de `Cor` limitam as cores a
`Brancas` e `Pretas`, permitindo no máximo um jogador por cor.

### 2.6 Movimentos

A tabela `MOVIMENTO` registra os movimentos de cada jogo. A chave
primária composta por `IdJogo` e `IdM` identifica cada movimento pela
sua ordem dentro da partida. Assim, o mesmo número de movimento pode
aparecer em jogos diferentes.

## 3. Restrições de integridade

### 3.1 Restrições garantidas pelo banco

As seguintes regras são garantidas por chaves, restrições `CHECK`,
`UNIQUE` e triggers:

-   **Árbitro e jogadores de países iguais:** triggers verificam a
    nacionalidade do árbitro e dos jogadores ao inserir ou alterar
    jogadores, árbitro ou país do participante.
-   **Entradas vendidas e capacidade do salão:** triggers impedem que a
    quantidade de entradas vendidas ultrapasse a capacidade, inclusive
    quando um jogo é alterado ou a capacidade do salão é reduzida.
    `NULL` é permitido enquanto a informação não estiver cadastrada.
-   **Jogador contra si mesmo:** a chave primária de `JOGADOR_JOGA_JOGO`
    impede que o mesmo jogador seja associado duas vezes à mesma
    partida.
-   **No máximo dois jogadores por jogo:** triggers impedem a inclusão
    de um terceiro jogador. A restrição de unicidade da cor também
    limita a partida a um jogador de brancas e um de pretas.
-   **Um jogo por salão e dia:** garantido por
    `UNIQUE (CodSal, Ano, Mes, Dia)`.
-   **Datas, nível, capacidade, entradas e cor:** validados por
    restrições `CHECK`.

### 3.2 Restrições de cardinalidade mínima

Há regras que não podem ser garantidas completamente por triggers comuns
no MySQL:

-   Todo jogo deve ter exatamente dois jogadores.
-   Todo participante deve participar de pelo menos um jogo.
-   Todo jogo deve ter pelo menos um movimento.

As triggers conseguem impedir que registros já completos sejam alterados
ou excluídos de forma a violar essas regras. Também impedem que um jogo
receba mais de dois jogadores.

O problema ocorre na criação: o registro principal precisa existir antes
dos registros relacionados, por causa das chaves estrangeiras. Como o
MySQL não oferece restrições adiadas até o `COMMIT`, uma trigger
executada a cada inserção não consegue exigir que todos os registros
relacionados já existam naquele momento.

Para contornar isso, foi criada a procedure transacional
`cadastrar_jogo_completo`, que insere o jogo, os dois jogadores e o
primeiro movimento em uma única operação. Se alguma etapa falhar, a
transação é desfeita com `ROLLBACK`. Inserções diretas fora da procedure
ainda podem criar registros incompletos.

## 4. Análise das consultas SQL

As cinco consultas analisadas são compatíveis com o esquema `torneio_db`
e não exigem alterações nas tabelas.

### Consulta 1 --- Hotel onde ocorreram mais jogos

A consulta relaciona `JOGO` com `SALAO` e agrupa os resultados por
hotel. Para não deixar de mostrar hotéis empatados na primeira posição,
utiliza uma comparação com a maior quantidade de jogos, em vez de
`ORDER BY COUNT(*) DESC LIMIT 1`.

### Consulta 2 --- Árbitros que apitaram jogos com jogadores do Brasil

A consulta relaciona jogo, árbitro, participante e país. Também
relaciona os jogadores da partida às suas informações de país e filtra
os participantes enviados pelo Brasil.

É utilizado `DISTINCT` para evitar que o mesmo árbitro apareça mais de
uma vez. O país pode ser substituído por outro valor.

### Consulta 3 --- Jogadores que atuaram somente em hotéis onde estavam hospedados

A consulta utiliza `EXISTS` e `NOT EXISTS` para selecionar jogadores que
possuem partidas e não possuem jogo em hotel no qual não tenham registro
de hospedagem.

Na versão básica, basta existir um vínculo entre o jogador e o hotel.
Não é verificado se a data do jogo está dentro do período da hospedagem.

Se essa verificação for necessária, a data do jogo deve ser comparada
com `DataEntrada` e `DataSaida` da hospedagem.

### Consulta 4 --- Participantes que já foram jogadores e árbitros

A consulta agrupa os registros de `PARTICIPANTE_CAMPEONATO` por
participante e seleciona aqueles que possuem os dois valores de
`TipoParticip`: `Jogador` e `Arbitro`.

Isso considera o histórico de todos os campeonatos. Portanto, uma pessoa
pode aparecer por ter exercido os dois papéis em campeonatos diferentes.

### Consulta 5 --- Programação dos jogos por hotel

A consulta apresenta os jogos de cada hotel, ordenados por data e
identificador do salão, incluindo os dados dos jogadores, suas cores e
os dados do árbitro.

O enunciado menciona ordenar pelo nome do salão, mas a tabela `SALAO`
não possui esse atributo. Por isso, a ordenação utiliza `IdSal` como
alternativa. A consulta utiliza dois relacionamentos com
`JOGADOR_JOGA_JOGO`, um para cada cor, para apresentar os dois jogadores
na mesma linha.

## 5. Pontos de atenção

-   A separação entre `JOGADOR` e `ARBITRO` garante que um jogo
    referencie alguém cadastrado no papel correto. A regra de impedir os
    dois papéis no mesmo campeonato precisa ser verificada
    separadamente.
-   A procedure `cadastrar_jogo_completo` deve ser utilizada para criar
    partidas completas. Inserções diretas podem deixar o banco em um
    estado incompleto.
-   A consulta de hospedagem, na versão básica, verifica apenas se o
    participante já esteve hospedado no hotel. Para exigir que a
    hospedagem cubra a data do jogo, é necessário comparar as datas.
-   A tabela `SALAO` não possui nome próprio; por isso, a consulta de
    programação usa o identificador do salão na ordenação.
