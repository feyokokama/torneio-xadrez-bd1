USE torneio_db;

-- Preparando um jogo vazio para testar inserts e updates sem bater no limite de 2 jogadores antes da hora
INSERT INTO JOGO (CodJogo, CodSal, NumArb, NomeCamp, EntrVend, Ano, Mes, Dia)
VALUES (99, 1, 141, 'Mundial Sao Paulo 2026', 10, 2026, 12, 25);

-- ==========================================
-- TESTES DE TRIGGERS
-- ==========================================

-- Jogador e arbitro do mesmo pais (Brasil = 1)
INSERT INTO JOGADOR_JOGA_JOGO (NumJogador, CodJogo, Cor) VALUES (102, 99, 'Brancas');
UPDATE JOGADOR_JOGA_JOGO SET NumJogador = 101 WHERE CodJogo = 1 AND NumJogador = 113;

-- Limite de 2 jogadores por jogo
INSERT INTO JOGADOR_JOGA_JOGO (NumJogador, CodJogo, Cor) VALUES (105, 1, 'Brancas');
UPDATE JOGADOR_JOGA_JOGO SET CodJogo = 99 WHERE CodJogo = 1 AND NumJogador = 113;
DELETE FROM JOGADOR_JOGA_JOGO WHERE CodJogo = 1 AND NumJogador = 113;

-- Tipo de participacao incompativel
INSERT INTO JOGADOR (NumJogador, Nivel) VALUES (145, 5);
INSERT INTO ARBITRO (NumArb) VALUES (102);

-- Jogador nao pode ficar sem jogo (103 so esta no jogo 4)
DELETE FROM JOGADOR_JOGA_JOGO WHERE NumJogador = 103;
UPDATE JOGADOR_JOGA_JOGO SET NumJogador = 105 WHERE CodJogo = 4 AND NumJogador = 103;

-- Arbitro nao pode ficar sem jogo (143 so apita o jogo 2)
DELETE FROM JOGO WHERE CodJogo = 2;
UPDATE JOGO SET NumArb = 141 WHERE CodJogo = 2;

-- Jogo precisa de pelo menos 1 movimento (deixando o jogo 31 com apenas 1 lance)
DELETE FROM MOVIMENTO WHERE IdJogo = 31 AND IdM IN (2, 3);
DELETE FROM MOVIMENTO WHERE IdJogo = 31 AND IdM = 1;
UPDATE MOVIMENTO SET IdJogo = 1, IdM = 99 WHERE IdJogo = 31 AND IdM = 1;

-- ==========================================
-- TESTES DE PROCEDURES (DEVEM DAR ROLLBACK)
-- ==========================================

-- Pais 999 nao existe
CALL cadastrar_jogador(200, 999, 'Carlos Mendes', 'Rua A, 123', '11-98888-7777', 1, 5, 'Brancas');

-- Arbitro 141 e jogador 102 sao ambos do Brasil
CALL cadastrar_jogo_completo(100, 1, 141, 'Mundial Sao Paulo 2026', 50, 2026, 12, 30, 102, 'Brancas', 108, 'Pretas', 1, '1. e4', 'Abertura');

-- ==========================================
-- TESTES DE CONSTRAINTS (CHECK, UNIQUE, FK)
-- ==========================================

-- Nivel fora de 1 a 10
INSERT INTO JOGADOR (NumJogador, Nivel) VALUES (101, 15);

-- TipoParticip invalido
INSERT INTO PARTICIPANTE_CAMPEONATO (NumAssoc, NomeCamp, TipoParticip) VALUES (102, 'Copa Internacional 2025', 'Espectador');

-- Data de saida menor que entrada
INSERT INTO HOTEL_ACOMODA_PARTICIPANTE (NumAssoc, NomeHotel, DataEntrada, DataSaida) VALUES (101, 'Hotel Fasano', '2026-05-10', '2026-05-05');

-- Capacidade invalida
INSERT INTO SALAO (IdSal, NomeHotel, Capacidade) VALUES (50, 'Hotel Ibis', 0);

-- Data inexistente (2026 nao e bissexto)
INSERT INTO JOGO (CodJogo, CodSal, NumArb, NomeCamp, EntrVend, Ano, Mes, Dia) VALUES (101, 1, 141, 'Mundial Sao Paulo 2026', 10, 2026, 2, 29);

-- Entradas vendidas negativas
INSERT INTO JOGO (CodJogo, CodSal, NumArb, NomeCamp, EntrVend, Ano, Mes, Dia) VALUES (102, 1, 141, 'Mundial Sao Paulo 2026', -5, 2026, 5, 10);

-- Conflito de salao e data (Jogo 1 ja usa o salao 10 em 04/01/2025)
INSERT INTO JOGO (CodJogo, CodSal, NumArb, NomeCamp, EntrVend, Ano, Mes, Dia) VALUES (103, 10, 142, 'Copa Internacional 2025', 20, 2025, 1, 4);

-- Cor invalida
INSERT INTO JOGADOR_JOGA_JOGO (NumJogador, CodJogo, Cor) VALUES (105, 99, 'Azuis');

-- FK impedindo apagar pais em uso
DELETE FROM PAIS WHERE NumPais = 1;
