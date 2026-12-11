USE torneio_db;

-- CONSULTA 1: Qual foi o hotel onde mais jogos foram realizados e quantos foram?
-- (Usa subquery com MAX para retornar todos os hotéis em caso de empate)
SELECT
    S.NomeHotel AS Hotel,
    COUNT(J.CodJogo) AS TotalJogos
FROM JOGO J
JOIN SALAO S ON J.CodSal = S.IdSal
GROUP BY S.NomeHotel
HAVING COUNT(J.CodJogo) = (
    SELECT MAX(QtdJogos)
    FROM (
        SELECT COUNT(J2.CodJogo) AS QtdJogos
        FROM JOGO J2
        JOIN SALAO S2 ON J2.CodSal = S2.IdSal
        GROUP BY S2.NomeHotel
    ) AS ContagemPorHotel
);


-- CONSULTA 2: Quais árbitros (nome e país) arbitraram jogos para jogadores do Brasil?
SELECT DISTINCT
    PA.NumAssoc AS NumArbitro,
    PA.NomeAssoc AS NomeArbitro,
    PaisArb.NomePais AS PaisArbitro
FROM JOGO J
JOIN ARBITRO A ON J.NumArb = A.NumArb
JOIN PARTICIPANTE PA ON A.NumArb = PA.NumAssoc
JOIN PAIS PaisArb ON PA.CodPais = PaisArb.NumPais
JOIN JOGADOR_JOGA_JOGO JJ ON J.CodJogo = JJ.CodJogo
JOIN PARTICIPANTE PJ ON JJ.NumJogador = PJ.NumAssoc
JOIN PAIS PaisJog ON PJ.CodPais = PaisJog.NumPais
WHERE PaisJog.NomePais = 'Brasil';


-- CONSULTA 3: Quais jogadores jogaram SOMENTE em jogos localizados em hotéis onde estavam acomodados?
SELECT
    P.NumAssoc AS NumJogador,
    P.NomeAssoc AS NomeJogador
FROM JOGADOR JG
JOIN PARTICIPANTE P ON JG.NumJogador = P.NumAssoc
WHERE EXISTS (
    SELECT 1
    FROM JOGADOR_JOGA_JOGO JJ_EXISTE
    WHERE JJ_EXISTE.NumJogador = JG.NumJogador
)
AND NOT EXISTS (
    SELECT 1
    FROM JOGADOR_JOGA_JOGO JJ
    JOIN JOGO J ON JJ.CodJogo = J.CodJogo
    JOIN SALAO S ON J.CodSal = S.IdSal
    WHERE JJ.NumJogador = JG.NumJogador
      AND NOT EXISTS (
          SELECT 1
          FROM HOTEL_ACOMODA_PARTICIPANTE HAP
          WHERE HAP.NumAssoc = JG.NumJogador
            AND HAP.NomeHotel = S.NomeHotel
      )
);


-- CONSULTA 4: Lista os nomes dos participantes que tenham sido jogadores ev árbitros analisando todos os campeonatos.
SELECT
    P.NumAssoc,
    P.NomeAssoc AS NomeParticipante
FROM PARTICIPANTE P
JOIN PARTICIPANTE_CAMPEONATO PC ON P.NumAssoc = PC.NumAssoc
GROUP BY P.NumAssoc, P.NomeAssoc
HAVING COUNT(DISTINCT PC.TipoParticip) = 2;


-- CONSULTA 5: Programação dos jogos por hotel, ordenados por data e nome/id do salão, indicando jogadores (nome, país, cor) e árbitro (nome, país).
SELECT
    S.NomeHotel AS Hotel,
    S.IdSal AS Salao,
    CONCAT(LPAD(J.Dia, 2, '0'), '/', LPAD(J.Mes, 2, '0'), '/', J.Ano) AS DataJogo,
    J.CodJogo,
    J.NomeCamp AS Campeonato,
    PB.NomeAssoc AS Jogador_Brancas,
    PaisB.NomePais AS Pais_Brancas,
    PP.NomeAssoc AS Jogador_Pretas,
    PaisP.NomePais AS Pais_Pretas,
    PA.NomeAssoc AS Arbitro,
    PaisA.NomePais AS Pais_Arbitro
FROM JOGO J
JOIN SALAO S ON J.CodSal = S.IdSal
JOIN ARBITRO A ON J.NumArb = A.NumArb
JOIN PARTICIPANTE PA ON A.NumArb = PA.NumAssoc
JOIN PAIS PaisA ON PA.CodPais = PaisA.NumPais
-- Jogador das Brancas
JOIN JOGADOR_JOGA_JOGO JJB ON J.CodJogo = JJB.CodJogo AND JJB.Cor = 'Brancas'
JOIN PARTICIPANTE PB ON JJB.NumJogador = PB.NumAssoc
JOIN PAIS PaisB ON PB.CodPais = PaisB.NumPais
-- Jogador das Pretas
JOIN JOGADOR_JOGA_JOGO JJP ON J.CodJogo = JJP.CodJogo AND JJP.Cor = 'Pretas'
JOIN PARTICIPANTE PP ON JJP.NumJogador = PP.NumAssoc
JOIN PAIS PaisP ON PP.CodPais = PaisP.NumPais
ORDER BY S.NomeHotel ASC, J.Ano ASC, J.Mes ASC, J.Dia ASC, S.IdSal ASC;
