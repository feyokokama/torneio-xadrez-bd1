# Sistema de Gestão de Campeonato de Xadrez (`torneio_db`)

Projeto de Banco de Dados implementado em **MySQL / MariaDB** com aplicação de consultas em **Java (JDBC)** e script gerador de massa de dados em **Python**.

O objetivo da aplicação Java (`MenuTorneioXadrez`) é fornecer uma interface interativa via terminal conectada ao banco `torneio_db`, permitindo extrair relatórios gerenciais sobre partidas, jogadores, árbitros e hospedagens, além de validar as regras de integridade implementadas no SGBD.

---

## 📁 Estrutura de Arquivos

```
.
├── README.md                       # Este arquivo de instruções
├── resumo_sql.md                   # Resumo da modelagem e consultas SQL
├── scripts/
│   ├── 01_tabelas.sql              # Criação do banco de dados, tabelas e chaves (DDL)
│   ├── 02_triggers_procedures.sql  # Restrições de integridade (Triggers e Stored Procedure)
│   ├── 03_inserts_gerados.sql      # Script SQL de carga inicial (gerado via Python)
│   ├── 04_consultas.sql            # As 5 consultas analíticas em SQL puro
│   └── gerar_inserts.py            # Gerador automático de dados válidos em Python
└── Workbench/
    ├── MenuTorneioXadrez.class     # Bytecode Java compilado
    ├── MenuTorneioXadrez.java      # Aplicação console com menu interativo (JDBC)
    └── mysql-connector-j-8.4.0.jar # Driver JDBC do MySQL/MariaDB
```

---

## Pré-requisitos

- **SGBD:** MySQL 8.0+ ou MariaDB 10.6+ em execução na porta `3306`
- **Java:** JDK 11 ou superior (`javac` e `java`)
- **Driver JDBC:** `mysql-connector-j-8.4.0.jar` (incluso na pasta `Workbench/`)
- *(Opcional)* **Python 3:** Necessário apenas caso deseje gerar uma nova massa de dados com o `scripts/gerar_inserts.py` (o arquivo `03_inserts_gerados.sql` já está pronto para uso).

---

## Passo 1: Criação e Carga do Banco de Dados

Execute os scripts SQL da pasta `scripts/` **exatamente na ordem abaixo** pelo MySQL Workbench ou via terminal:

1. **`scripts/01_tabelas.sql`** — Cria o banco `torneio_db` e todas as tabelas base e associativas.
2. **`scripts/02_triggers_procedures.sql`** — Cria as *triggers* de validação de regras de negócio e a *stored procedure* transacional `cadastrar_jogo_completo`.
3. **`scripts/03_inserts_gerados.sql`** — Popula o banco com países, campeonatos, jogadores, árbitros, hotéis, salões, acomodações, jogos e movimentos.

### Via terminal — Linux / macOS (a partir da raiz do projeto):
```bash
mysql -u seu_usuario -p < scripts/01_tabelas.sql
mysql -u seu_usuario -p < scripts/02_triggers_procedures.sql
mysql -u seu_usuario -p < scripts/03_inserts_gerados.sql
```

### Via terminal — Windows (CMD, a partir da raiz do projeto):
```cmd
mysql -u seu_usuario -p < scripts\01_tabelas.sql
mysql -u seu_usuario -p < scripts\02_triggers_procedures.sql
mysql -u seu_usuario -p < scripts\03_inserts_gerados.sql
```

*(Nota para Linux / MariaDB: certifique-se de usar um usuário configurado com autenticação por senha via TCP/IP em `localhost:3306` para conexão com o JDBC e o Workbench).*

### (Opcional) Gerar nova massa de dados com Python
Caso deseje regerar o arquivo `scripts/03_inserts_gerados.sql` com novos registros aleatórios válidos, entre na pasta `scripts/` e execute:

```bash
# Linux / macOS
cd scripts
python3 gerar_inserts.py

# Windows
cd scripts
python gerar_inserts.py
```

---

## Passo 2: Configurar Credenciais no Código Java

Antes de compilar (caso precise alterar o acesso), abra o arquivo `Workbench/MenuTorneioXadrez.java` e ajuste as constantes de conexão nas linhas **12 a 14**:

```java
private static final String URL = "jdbc:mysql://localhost:3306/torneio_db?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
private static final String USER = "root";
private static final String PASSWORD = "SUA_SENHA_AQUI";
```

---

## Passo 3: Compilar e Executar a Aplicação Java

Abra o terminal, entre na pasta `Workbench/` e execute os comandos correspondentes ao seu sistema operacional (como o `.class` já está na pasta, você pode rodar diretamente o comando `java` caso não tenha alterado o `.java`):

### Linux / macOS:
```bash
cd Workbench
javac -cp ".:mysql-connector-j-8.4.0.jar" MenuTorneioXadrez.java
java -cp ".:mysql-connector-j-8.4.0.jar" MenuTorneioXadrez
```

### Windows (CMD / PowerShell):
```cmd
cd Workbench
javac -cp ".;mysql-connector-j-8.4.0.jar" MenuTorneioXadrez.java
java -cp ".;mysql-connector-j-8.4.0.jar" MenuTorneioXadrez
```

---

## Funcionalidades do Menu Interativo

Ao iniciar o programa, estarão disponíveis as seguintes opções:

1. **Consulta 1:** Exibe o(s) hotel(is) onde mais jogos foram realizados e o total de partidas.
2. **Consulta 2:** Lista os árbitros (nome e país) que arbitraram partidas para jogadores de um país **X** informado (padrão: `Brasil`; outros cadastrados: `Noruega`, `India`, `Estados Unidos`, `Argentina`, `Franca`).
3. **Consulta 3:** Lista os jogadores que jogaram **somente** em partidas localizadas nos hotéis onde estavam acomodados.
4. **Consulta 4:** Lista os participantes que atuaram tanto como jogadores quanto como árbitros considerando todos os campeonatos.
5. **Consulta 5:** Exibe a programação completa dos jogos por hotel, ordenados por data e salão, com filtro opcional por Hotel (**Y**) e Campeonato (**Z**).
6. **Teste das Restrições:** Executa automaticamente 7 operações inválidas no banco para demonstrar o bloqueio pelas *Triggers* e *Constraints* (`SQLSTATE 45000`).
0. **Sair:** Encerra a aplicação.
