
import random

# =========================================
# CONFIGURACOES
# =========================================

QTD_JOGADORES = 40
QTD_ARBITROS = 12
QTD_JOGOS = 50

ARQUIVO_SAIDA = "03_inserts_gerados.sql"

# Garante que todos os jogadores e arbitros possam participar
if QTD_JOGOS * 2 < QTD_JOGADORES:
    raise ValueError("Aumente QTD_JOGOS para que todos os jogadores participem.")

if QTD_JOGOS < QTD_ARBITROS:
    raise ValueError("Aumente QTD_JOGOS para que todos os arbitros possam participar.")


# =========================================
# DADOS POSSIVEIS
# =========================================

paises = [
    (1, "Brasil", 120),
    (2, "Noruega", 45),
    (3, "India", 210),
    (4, "Estados Unidos", 180),
    (5, "Argentina", 60),
    (6, "Franca", 95),
    (7, "Alemanha", 130),
    (8, "Japao", 75),
    (9, "Russia", 160),
    (10, "Espanha", 85),
]

campeonatos = [
    ("Mundial Sao Paulo 2026", 2026),
    ("Mundial Londres 2024", 2024),
    ("Pan-Americano 2023", 2023),
    ("Copa Internacional 2025", 2025),
    ("Torneio Continental 2026", 2026),
]

hoteis = [
    ("Hotel Renaissance", "Alameda Santos, 2233 - SP", "11-3069-2233"),
    ("Hotel Tivoli Mofarrej", "Alameda Santos, 1437 - SP", "11-3146-5900"),
    ("Hotel Unique", "Av. Brigadeiro Luis Antonio, 4700 - SP", "11-3055-4700"),
    ("Hotel Fasano", "Rua Vittorio Fasano, 88 - SP", "11-3896-4000"),
    ("Hotel Hilton", "Av. das Nacoes Unidas, 12901 - SP", "11-2845-0000"),
    ("Hotel Ibis", "Av. Paulista, 2355 - SP", "11-3523-3000"),
]

saloes = [
    (1, "Hotel Renaissance", 150),
    (2, "Hotel Renaissance", 80),
    (3, "Hotel Tivoli Mofarrej", 120),
    (4, "Hotel Unique", 200),
    (5, "Hotel Unique", 90),
    (6, "Hotel Fasano", 100),
    (7, "Hotel Fasano", 60),
    (8, "Hotel Hilton", 180),
    (9, "Hotel Hilton", 110),
    (10, "Hotel Ibis", 70),
    (11, "Hotel Ibis", 50),
    (12, "Hotel Tivoli Mofarrej", 160),
]

medios_possiveis = [
    "Televisao 4K",
    "Radio",
    "Video Telao",
    "Streaming Oficial",
    "Internet",
    "Painel Eletronico",
    "Transmissao Internacional",
    "Camera 360 Graus",
]

nomes = [
    "Rafael", "Luis", "Magnus", "Gukesh", "Hikaru", "Carlos",
    "Herman", "Anand", "Fabiano", "Ian", "Alireza", "Wesley",
    "Levon", "Maxime", "Ding", "Anish", "Jan", "Vidit",
    "Pragg", "Nodirbek", "Teimour", "Alexandre", "Daniel",
    "Gabriel", "Pedro", "Lucas", "Mateus", "Bruno", "Andre",
    "Fernando", "Eduardo", "Ricardo", "Thiago", "Marcos",
    "Diego", "Jose", "Miguel", "Arthur", "Henrique", "Samuel",
    "Oliver", "Noah", "Liam", "Ethan", "Leo", "David",
]

sobrenomes = [
    "Leitao", "Supi", "Carlsen", "Dommaraju", "Nakamura",
    "Garcia", "Claudius", "Viswanathan", "Caruana",
    "Nepomniachtchi", "Firouzja", "So", "Aronian",
    "Vachier", "Liren", "Giri", "Duda", "Gujrathi",
    "Rameshbabu", "Abdusattorov", "Silva", "Santos",
    "Oliveira", "Costa", "Pereira", "Almeida", "Ferreira",
    "Rodriguez", "Martinez", "Lopez", "Schmidt",
    "Muller", "Tanaka", "Yamada", "Ivanov", "Petrov",
    "Andersson", "Dubois", "Moreau", "Rossi",
]

ruas = [
    "Rua das Flores",
    "Avenida Central",
    "Rua dos Campeoes",
    "Alameda dos Jogos",
    "Rua Sao Paulo",
    "Avenida Brasil",
    "Rua das Palmeiras",
    "Rua Internacional",
    "Avenida dos Mestres",
    "Rua do Xadrez",
]

jogadas_exemplo = [
    "1. e4", "1. d4", "1. c4", "1. Nf3",
    "1... c5", "1... e5", "1... Nf6",
    "2. Nf3", "2. c4", "2. Nc3",
    "2... d6", "2... Nc6", "2... e6",
    "3. Bb5", "3. Bc4", "3. d5",
    "3... a6", "3... Bb4", "3... Be7",
    "4. O-O", "4. d3", "4. Bg5",
    "4... O-O", "4... d6", "4... h6",
    "5. Re1", "5. h3", "5. a4",
]

comentarios_exemplo = [
    "Abertura classica",
    "Lance teorico",
    "Pressao no centro",
    "Desenvolvimento das pecas",
    "Lance solido",
    "Disputa pelo controle do centro",
    "Preparacao para o roque",
    "Ataque pelas laterais",
    "Troca de pecas",
    "Defesa da posicao",
    "Jogada estrategica",
    "Pressao sobre o adversario",
    "Erro de posicionamento",
    "Boa oportunidade de ataque",
    "Finalizacao da partida",
]


# =========================================
# FUNCOES AUXILIARES
# =========================================

def sql_texto(valor):
    """Prepara textos para serem usados em comandos SQL."""
    return str(valor).replace("\\", "\\\\").replace("'", "''")


def escolher_nome(nomes_usados):
    """Gera um nome completo que ainda nao foi utilizado."""
    while True:
        nome = f"{random.choice(nomes)} {random.choice(sobrenomes)}"

        if nome not in nomes_usados:
            nomes_usados.add(nome)
            return nome


def inserir(linhas, comando):
    linhas.append(comando)


# =========================================
# INICIO DO ARQUIVO
# =========================================

linhas = [
    "USE torneio_db;",
    "",
    "SET FOREIGN_KEY_CHECKS = 1;",
]


# =========================================
# 1. PAISES
# =========================================

linhas.append("""
-- =========================================
-- PAISES
-- =========================================
""")

for num, nome, clubes in paises:
    inserir(
        linhas,
        f"INSERT INTO PAIS (NumPais, NomePais, NumClubes) "
        f"VALUES ({num}, '{sql_texto(nome)}', {clubes});"
    )


# =========================================
# 2. CAMPEONATOS
# =========================================

linhas.append("""
-- =========================================
-- CAMPEONATOS
-- =========================================
""")

for nome_camp, ano in campeonatos:
    inserir(
        linhas,
        f"INSERT INTO CAMPEONATO (NomeCamp) "
        f"VALUES ('{sql_texto(nome_camp)}');"
    )


# =========================================
# 3. PARTICIPANTES, JOGADORES E ARBITROS
# =========================================

linhas.append("""
-- =========================================
-- PARTICIPANTES, JOGADORES E ARBITROS
-- =========================================
""")

jogadores = {}
arbitros = {}

nomes_usados = set()

for i in range(1, QTD_JOGADORES + QTD_ARBITROS + 1):

    num_assoc = 100 + i

    if i <= QTD_JOGADORES:

        # Os tres primeiros jogadores sao brasileiros
        if i <= 3:
            cod_pais = 1
        else:
            cod_pais = random.choice([p[0] for p in paises])

    else:

        # Distribui os primeiros arbitros entre os paises.
        # Isso garante que sempre existam arbitros de paises
        # diferentes dos dois jogadores de uma partida.
        indice_arb = i - QTD_JOGADORES

        if indice_arb <= len(paises):
            cod_pais = paises[indice_arb - 1][0]
        else:
            cod_pais = random.choice([p[0] for p in paises])

    nome_completo = escolher_nome(nomes_usados)

    endereco = (
        f"{random.choice(ruas)}, "
        f"{random.randint(10, 9999)}"
    )

    tel = (
        f"11-9{random.randint(1000, 9999)}-"
        f"{random.randint(1000, 9999)}"
    )

    inserir(
        linhas,
        f"INSERT INTO PARTICIPANTE "
        f"(NumAssoc, CodPais, NomeAssoc, Endereco, TelContato) "
        f"VALUES ({num_assoc}, {cod_pais}, "
        f"'{sql_texto(nome_completo)}', "
        f"'{sql_texto(endereco)}', '{tel}');"
    )

    # -----------------------------
    # JOGADORES
    # -----------------------------

    if i <= QTD_JOGADORES:

        jogadores[num_assoc] = cod_pais

        nivel = random.randint(1, 10)

        inserir(
            linhas,
            f"INSERT INTO PARTICIPANTE_CAMPEONATO "
            f"(NumAssoc, NomeCamp, TipoParticip) "
            f"VALUES ({num_assoc}, "
            f"'Mundial Sao Paulo 2026', 'Jogador');"
        )

        inserir(
            linhas,
            f"INSERT INTO JOGADOR (NumJogador, Nivel) "
            f"VALUES ({num_assoc}, {nivel});"
        )

        # Alguns jogadores tambem aparecem como arbitros
        # em campeonatos diferentes.
        if i in (1, 4, 7, 10):

            inserir(
                linhas,
                f"INSERT INTO PARTICIPANTE_CAMPEONATO "
                f"(NumAssoc, NomeCamp, TipoParticip) "
                f"VALUES ({num_assoc}, "
                f"'Pan-Americano 2023', 'Arbitro');"
            )

    # -----------------------------
    # ARBITROS
    # -----------------------------

    else:

        arbitros[num_assoc] = cod_pais

        inserir(
            linhas,
            f"INSERT INTO PARTICIPANTE_CAMPEONATO "
            f"(NumAssoc, NomeCamp, TipoParticip) "
            f"VALUES ({num_assoc}, "
            f"'Mundial Sao Paulo 2026', 'Arbitro');"
        )

        inserir(
            linhas,
            f"INSERT INTO ARBITRO (NumArb) "
            f"VALUES ({num_assoc});"
        )

        # Alguns arbitros tambem aparecem como jogadores
        # em outros campeonatos.
        if num_assoc in (141, 142, 143, 144):

            inserir(
                linhas,
                f"INSERT INTO PARTICIPANTE_CAMPEONATO "
                f"(NumAssoc, NomeCamp, TipoParticip) "
                f"VALUES ({num_assoc}, "
                f"'Mundial Londres 2024', 'Jogador');"
            )


# =========================================
# 4. HOTEIS, SALOES E MEIOS
# =========================================

linhas.append("""
-- =========================================
-- HOTEIS, SALOES E MEIOS
-- =========================================
""")

for nome_h, end_h, tel_h in hoteis:

    inserir(
        linhas,
        f"INSERT INTO HOTEL (NomeHotel, EndHotel, Telefone) "
        f"VALUES ('{sql_texto(nome_h)}', "
        f"'{sql_texto(end_h)}', '{tel_h}');"
    )


for id_sal, nome_h, capacidade in saloes:

    inserir(
        linhas,
        f"INSERT INTO SALAO (IdSal, NomeHotel, Capacidade) "
        f"VALUES ({id_sal}, '{sql_texto(nome_h)}', {capacidade});"
    )

    # Cada salao recebe entre 2 e 4 meios diferentes
    qtd_medios = random.randint(2, 4)

    meios_escolhidos = random.sample(
        medios_possiveis,
        k=qtd_medios
    )

    for medio in meios_escolhidos:

        inserir(
            linhas,
            f"INSERT INTO MEDIOSAL (IdSal, Medio) "
            f"VALUES ({id_sal}, '{sql_texto(medio)}');"
        )


# =========================================
# 5. JOGOS
# =========================================

linhas.append("""
-- =========================================
-- JOGOS
-- VIA PROCEDURE CADASTRAR_JOGO_COMPLETO
-- =========================================
""")

slots_salao_data = set()

hoteis_por_jogador = {
    jogador: set() for jogador in jogadores
}

jogadores_usados = set()
arbitros_usados = set()

for cod_jogo in range(1, QTD_JOGOS + 1):

    # -----------------------------
    # ESCOLHA DO CAMPEONATO
    # -----------------------------

    nome_camp, ano = random.choice(campeonatos)

    # -----------------------------
    # ESCOLHA DO SALAO E DATA
    # -----------------------------

    while True:

        id_sal, nome_hotel, capacidade = random.choice(saloes)

        mes = random.randint(1, 12)
        dia = random.randint(1, 28)

        chave = (id_sal, ano, mes, dia)

        if chave not in slots_salao_data:

            slots_salao_data.add(chave)
            break

    # -----------------------------
    # ESCOLHA DOS JOGADORES
    # -----------------------------

    pendentes_jog = [
        j for j in jogadores
        if j not in jogadores_usados
    ]

    if len(pendentes_jog) >= 2:

        j1, j2 = random.sample(pendentes_jog, 2)

    elif len(pendentes_jog) == 1:

        j1 = pendentes_jog[0]

        j2 = random.choice([
            j for j in jogadores if j != j1
        ])

    else:

        j1, j2 = random.sample(list(jogadores.keys()), 2)

    jogadores_usados.update([j1, j2])

    hoteis_por_jogador[j1].add(nome_hotel)
    hoteis_por_jogador[j2].add(nome_hotel)

    # -----------------------------
    # ESCOLHA DO ARBITRO
    # -----------------------------

    paises_bloqueados = {
        jogadores[j1],
        jogadores[j2]
    }

    arbitros_validos = [
        arb for arb, pais in arbitros.items()
        if pais not in paises_bloqueados
    ]

    if not arbitros_validos:
        raise ValueError(
            f"Nao existe arbitro valido para o jogo {cod_jogo}."
        )

    pendentes_arb = [
        arb for arb in arbitros_validos
        if arb not in arbitros_usados
    ]

    if pendentes_arb:
        arb = random.choice(pendentes_arb)
    else:
        arb = random.choice(arbitros_validos)

    arbitros_usados.add(arb)

    # -----------------------------
    # INGRESSOS E PRIMEIRO MOVIMENTO
    # -----------------------------

    entr_vend = random.randint(0, capacidade)

    jogada = random.choice(jogadas_exemplo)
    comentario = random.choice(comentarios_exemplo)

    # -----------------------------
    # CADASTRO DO JOGO COMPLETO
    # -----------------------------

    inserir(
        linhas,
        f"CALL cadastrar_jogo_completo("
        f"{cod_jogo}, {id_sal}, {arb}, "
        f"'{sql_texto(nome_camp)}', "
        f"{entr_vend}, {ano}, {mes}, {dia}, "
        f"{j1}, 'Brancas', "
        f"{j2}, 'Pretas', "
        f"1, '{sql_texto(jogada)}', "
        f"'{sql_texto(comentario)}');"
    )

    # -----------------------------
    # MOVIMENTOS EXTRAS
    # -----------------------------

    qtd_movimentos = random.randint(3, 8)

    for id_m in range(2, qtd_movimentos + 1):

        jogada = random.choice(jogadas_exemplo)
        comentario = random.choice(comentarios_exemplo)

        inserir(
            linhas,
            f"INSERT INTO MOVIMENTO "
            f"(IdJogo, IdM, Jogada, Comentario) "
            f"VALUES ({cod_jogo}, {id_m}, "
            f"'{sql_texto(jogada)}', "
            f"'{sql_texto(comentario)}');"
        )


# =========================================
# 6. ACOMODACOES
# =========================================

linhas.append("""
-- =========================================
-- ACOMODACOES
-- =========================================
""")

# Todos os registros usam um periodo amplo para
# abranger os campeonatos de 2023 ate 2026.

for idx, (num_jog, hoteis_jogados) in enumerate(
    hoteis_por_jogador.items()
):

    hoteis_fora = [
        h for h, _, _ in hoteis
        if h not in hoteis_jogados
    ]

    # Metade fica hospedada em todos os hoteis
    # onde disputou partidas.
    if idx % 2 == 0 or not hoteis_fora:

        for hotel in sorted(hoteis_jogados):

            inserir(
                linhas,
                f"INSERT INTO HOTEL_ACOMODA_PARTICIPANTE "
                f"(NumAssoc, NomeHotel, DataEntrada, DataSaida) "
                f"VALUES ({num_jog}, "
                f"'{sql_texto(hotel)}', "
                f"'2023-01-01', '2026-12-31');"
            )

    # A outra metade fica hospedada em um hotel
    # onde nao disputou nenhuma partida.
    else:

        hotel = random.choice(hoteis_fora)

        inserir(
            linhas,
            f"INSERT INTO HOTEL_ACOMODA_PARTICIPANTE "
            f"(NumAssoc, NomeHotel, DataEntrada, DataSaida) "
            f"VALUES ({num_jog}, "
            f"'{sql_texto(hotel)}', "
            f"'2023-01-01', '2026-12-31');"
        )


# Os arbitros tambem recebem hospedagens variadas.
for num_arb in arbitros:

    qtd_hoteis = random.randint(1, 3)

    hoteis_escolhidos = random.sample(
        [h[0] for h in hoteis],
        k=qtd_hoteis
    )

    for hotel in hoteis_escolhidos:

        inserir(
            linhas,
            f"INSERT INTO HOTEL_ACOMODA_PARTICIPANTE "
            f"(NumAssoc, NomeHotel, DataEntrada, DataSaida) "
            f"VALUES ({num_arb}, "
            f"'{sql_texto(hotel)}', "
            f"'2023-01-01', '2026-12-31');"
        )


# =========================================
# 7. GERACAO DO ARQUIVO
# =========================================

with open(ARQUIVO_SAIDA, "w", encoding="utf-8") as arquivo:

    arquivo.write("\n".join(linhas))

print("Arquivo gerado com sucesso!")
print(f"Arquivo: {ARQUIVO_SAIDA}")
print(f"Jogadores: {len(jogadores)}")
print(f"Arbitros: {len(arbitros)}")
print(f"Jogos: {QTD_JOGOS}")
print(f"Hoteis: {len(hoteis)}")
print(f"Saloes: {len(saloes)}")
print(f"Campeonatos: {len(campeonatos)}")
print(f"Total de comandos SQL: {len(linhas)}")
