
USE torneio_db;

DROP TRIGGER IF EXISTS insert_sem_arb_e_jog_do_mesmo_pais_;
DROP TRIGGER IF EXISTS update_sem_arb_e_jog_do_mesmo_pais_;

DROP TRIGGER IF EXISTS insert_mais_de_dois_jogadores_no_jogo;
DROP TRIGGER IF EXISTS update_mais_de_dois_jogadores_no_jogo;
DROP TRIGGER IF EXISTS delete_menos_de_dois_jogadores;

DROP TRIGGER IF EXISTS insert_participante_tipopart;
DROP TRIGGER IF EXISTS insert_arbitro_tipopart;

DROP TRIGGER IF EXISTS update_jogador_deve_manter_um_jogo;
DROP TRIGGER IF EXISTS delete_jogador_deve_manter_um_jogo;

DROP TRIGGER IF EXISTS delete_arbitro_deve_manter_um_jogo;
DROP TRIGGER IF EXISTS update_arbitro_deve_manter_um_jogo;

DROP TRIGGER IF EXISTS delete_ultimo_movimento;
DROP TRIGGER IF EXISTS update_ultimo_movimento;

DROP PROCEDURE IF EXISTS cadastrar_jogador;
DROP PROCEDURE IF EXISTS cadastrar_arbitro;
DROP PROCEDURE IF EXISTS cadastrar_jogo_completo;


DELIMITER //


-- =====================================================
-- 1. EVITA JOGADOR DO MESMO PAIS QUE O ARBITRO
-- INSERT

CREATE TRIGGER insert_sem_arb_e_jog_do_mesmo_pais_
BEFORE INSERT ON JOGADOR_JOGA_JOGO
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1
        FROM JOGO J
        JOIN ARBITRO A
            ON J.NumArb = A.NumArb
        JOIN PARTICIPANTE PA
            ON A.NumArb = PA.NumAssoc
        JOIN PARTICIPANTE PJ
            ON PJ.NumAssoc = NEW.NumJogador
        WHERE J.CodJogo = NEW.CodJogo
          AND PA.CodPais = PJ.CodPais
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Jogador e arbitro nao podem ser do mesmo pais';
    END IF;
END//


-- =====================================================
-- 2. EVITA JOGADOR DO MESMO PAIS QUE O ARBITRO
-- UPDATE

CREATE TRIGGER update_sem_arb_e_jog_do_mesmo_pais_
BEFORE UPDATE ON JOGADOR_JOGA_JOGO
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1
        FROM JOGO J
        JOIN ARBITRO A
            ON J.NumArb = A.NumArb
        JOIN PARTICIPANTE PA
            ON A.NumArb = PA.NumAssoc
        JOIN PARTICIPANTE PJ
            ON PJ.NumAssoc = NEW.NumJogador
        WHERE J.CodJogo = NEW.CodJogo
          AND PA.CodPais = PJ.CodPais
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Jogador e arbitro nao podem ser do mesmo pais';
    END IF;
END//


-- =====================================================
-- 3. EVITA INSERIR MAIS DE DOIS JOGADORES NO JOGO

CREATE TRIGGER insert_mais_de_dois_jogadores_no_jogo
BEFORE INSERT ON JOGADOR_JOGA_JOGO
FOR EACH ROW
BEGIN
    IF (
        SELECT COUNT(*)
        FROM JOGADOR_JOGA_JOGO JJJ
        WHERE JJJ.CodJogo = NEW.CodJogo
    ) >= 2 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'O jogo ja possui dois jogadores';
    END IF;
END//


-- =====================================================
-- 4. EVITA UPDATE QUE DEIXE UM JOGO COM MENOS DE DOIS
-- OU MAIS DE DOIS JOGADORES

CREATE TRIGGER update_mais_de_dois_jogadores_no_jogo
BEFORE UPDATE ON JOGADOR_JOGA_JOGO
FOR EACH ROW
BEGIN
    IF OLD.CodJogo <> NEW.CodJogo THEN

        -- Verifica se o novo jogo ja possui dois jogadores
        IF (
            SELECT COUNT(*)
            FROM JOGADOR_JOGA_JOGO JJJ
            WHERE JJJ.CodJogo = NEW.CodJogo
        ) >= 2 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'O jogo de destino ja possui dois jogadores';
        END IF;

        -- Impede deixar o jogo antigo com menos de dois jogadores
        IF (
            SELECT COUNT(*)
            FROM JOGADOR_JOGA_JOGO JJJ
            WHERE JJJ.CodJogo = OLD.CodJogo
        ) <= 2 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'O jogo antigo precisa manter dois jogadores';
        END IF;

    END IF;
END//


-- =====================================================
-- 5. EVITA DELETAR UM DOS DOIS JOGADORES DO JOGO

CREATE TRIGGER delete_menos_de_dois_jogadores
BEFORE DELETE ON JOGADOR_JOGA_JOGO
FOR EACH ROW
BEGIN
    IF (
        SELECT COUNT(*)
        FROM JOGADOR_JOGA_JOGO JJJ
        WHERE JJJ.CodJogo = OLD.CodJogo
    ) <= 2 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'O jogo precisa manter dois jogadores';
    END IF;
END//


-- =====================================================
-- 6. JOGADOR DEVE POSSUIR TIPO JOGADOR

CREATE TRIGGER insert_participante_tipopart
BEFORE INSERT ON JOGADOR
FOR EACH ROW
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM PARTICIPANTE_CAMPEONATO PC
        WHERE PC.NumAssoc = NEW.NumJogador
          AND PC.TipoParticip = 'Jogador'
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Participante nao possui tipo Jogador';
    END IF;
END//


-- =====================================================
-- 7. ARBITRO DEVE POSSUIR TIPO ARBITRO

CREATE TRIGGER insert_arbitro_tipopart
BEFORE INSERT ON ARBITRO
FOR EACH ROW
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM PARTICIPANTE_CAMPEONATO PC
        WHERE PC.NumAssoc = NEW.NumArb
          AND PC.TipoParticip = 'Arbitro'
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Participante nao possui tipo Arbitro';
    END IF;
END//


-- =====================================================
-- 8. JOGADOR DEVE CONTINUAR EM PELO MENOS UM JOGO
-- UPDATE

CREATE TRIGGER update_jogador_deve_manter_um_jogo
BEFORE UPDATE ON JOGADOR_JOGA_JOGO
FOR EACH ROW
BEGIN
    IF OLD.NumJogador <> NEW.NumJogador THEN

        IF (
            SELECT COUNT(*)
            FROM JOGADOR_JOGA_JOGO JJJ
            WHERE JJJ.NumJogador = OLD.NumJogador
        ) <= 1 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Jogador precisa participar de pelo menos um jogo';
        END IF;

    END IF;
END//


-- =====================================================
-- 9. JOGADOR DEVE CONTINUAR EM PELO MENOS UM JOGO
-- DELETE

CREATE TRIGGER delete_jogador_deve_manter_um_jogo
BEFORE DELETE ON JOGADOR_JOGA_JOGO
FOR EACH ROW
BEGIN
    IF (
        SELECT COUNT(*)
        FROM JOGADOR_JOGA_JOGO JJJ
        WHERE JJJ.NumJogador = OLD.NumJogador
    ) <= 1 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Jogador precisa participar de pelo menos um jogo';
    END IF;
END//


-- =====================================================
-- 10. ARBITRO DEVE CONTINUAR EM PELO MENOS UM JOGO
-- DELETE

CREATE TRIGGER delete_arbitro_deve_manter_um_jogo
BEFORE DELETE ON JOGO
FOR EACH ROW
BEGIN
    IF (
        SELECT COUNT(*)
        FROM JOGO J
        WHERE J.NumArb = OLD.NumArb
    ) <= 1 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Arbitro precisa participar de pelo menos um jogo';
    END IF;
END//


-- =====================================================
-- 11. ARBITRO DEVE CONTINUAR EM PELO MENOS UM JOGO
-- UPDATE

CREATE TRIGGER update_arbitro_deve_manter_um_jogo
BEFORE UPDATE ON JOGO
FOR EACH ROW
BEGIN
    IF OLD.NumArb <> NEW.NumArb THEN

        IF (
            SELECT COUNT(*)
            FROM JOGO J
            WHERE J.NumArb = OLD.NumArb
        ) <= 1 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Arbitro precisa participar de pelo menos um jogo';
        END IF;

    END IF;
END//


-- =====================================================
-- 12. TODO JOGO DEVE MANTER PELO MENOS UM MOVIMENTO
-- DELETE

CREATE TRIGGER delete_ultimo_movimento
BEFORE DELETE ON MOVIMENTO
FOR EACH ROW
BEGIN
    IF (
        SELECT COUNT(*)
        FROM MOVIMENTO M
        WHERE M.IdJogo = OLD.IdJogo
    ) <= 1 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'O jogo precisa possuir pelo menos um movimento';
    END IF;
END//


-- =====================================================
-- 13. TODO JOGO DEVE MANTER PELO MENOS UM MOVIMENTO
-- UPDATE

CREATE TRIGGER update_ultimo_movimento
BEFORE UPDATE ON MOVIMENTO
FOR EACH ROW
BEGIN
    IF OLD.IdJogo <> NEW.IdJogo THEN

        IF (
            SELECT COUNT(*)
            FROM MOVIMENTO M
            WHERE M.IdJogo = OLD.IdJogo
        ) <= 1 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'O jogo antigo precisa manter pelo menos um movimento';
        END IF;

    END IF;
END//


-- =====================================================
-- 14. PROCEDURE PARA CADASTRAR JOGADOR EM UM JOGO

CREATE PROCEDURE cadastrar_jogador(
    IN p_NumAssoc INT,
    IN p_CodPais INT,
    IN p_NomeAssoc VARCHAR(100),
    IN p_Endereco VARCHAR(50),
    IN p_TelContato VARCHAR(20),
    IN p_CodJogo INT,
    IN p_Nivel INT,
    IN p_Cor VARCHAR(20)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    INSERT INTO PARTICIPANTE (
        NumAssoc,
        CodPais,
        NomeAssoc,
        Endereco,
        TelContato
    )
    VALUES (
        p_NumAssoc,
        p_CodPais,
        p_NomeAssoc,
        p_Endereco,
        p_TelContato
    );

    -- Registra o participante como jogador no campeonato do jogo
    INSERT INTO PARTICIPANTE_CAMPEONATO (
        NumAssoc,
        NomeCamp,
        TipoParticip
    )
    SELECT
        p_NumAssoc,
        J.NomeCamp,
        'Jogador'
    FROM JOGO J
    WHERE J.CodJogo = p_CodJogo;

    INSERT INTO JOGADOR (
        NumJogador,
        Nivel
    )
    VALUES (
        p_NumAssoc,
        p_Nivel
    );

    INSERT INTO JOGADOR_JOGA_JOGO (
        NumJogador,
        CodJogo,
        Cor
    )
    VALUES (
        p_NumAssoc,
        p_CodJogo,
        p_Cor
    );

    COMMIT;
END//


-- =====================================================
-- 15. PROCEDURE PARA CADASTRAR ARBITRO E CRIAR JOGO
-- COM DOIS JOGADORES E UM MOVIMENTO INICIAL

CREATE PROCEDURE cadastrar_arbitro(
    IN p_NumAssoc INT,
    IN p_CodPais INT,
    IN p_NomeAssoc VARCHAR(100),
    IN p_Endereco VARCHAR(50),
    IN p_TelContato VARCHAR(20),
    IN p_CodJogo INT,
    IN p_CodSal INT,
    IN p_NomeCamp VARCHAR(50),
    IN p_Ano INT,
    IN p_Mes INT,
    IN p_Dia INT,
    IN p_NumJogadorBrancas INT,
    IN p_NumJogadorPretas INT,
    IN p_Jogada VARCHAR(255)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    INSERT INTO PARTICIPANTE (
        NumAssoc,
        CodPais,
        NomeAssoc,
        Endereco,
        TelContato
    )
    VALUES (
        p_NumAssoc,
        p_CodPais,
        p_NomeAssoc,
        p_Endereco,
        p_TelContato
    );

    INSERT INTO PARTICIPANTE_CAMPEONATO (
        NumAssoc,
        NomeCamp,
        TipoParticip
    )
    VALUES (
        p_NumAssoc,
        p_NomeCamp,
        'Arbitro'
    );

    INSERT INTO ARBITRO (
        NumArb
    )
    VALUES (
        p_NumAssoc
    );

    INSERT INTO JOGO (
        CodJogo,
        CodSal,
        NumArb,
        NomeCamp,
        Ano,
        Mes,
        Dia
    )
    VALUES (
        p_CodJogo,
        p_CodSal,
        p_NumAssoc,
        p_NomeCamp,
        p_Ano,
        p_Mes,
        p_Dia
    );

    -- Insere o jogador das brancas
    INSERT INTO JOGADOR_JOGA_JOGO (
        NumJogador,
        CodJogo,
        Cor
    )
    VALUES (
        p_NumJogadorBrancas,
        p_CodJogo,
        'Brancas'
    );

    -- Insere o jogador das pretas
    INSERT INTO JOGADOR_JOGA_JOGO (
        NumJogador,
        CodJogo,
        Cor
    )
    VALUES (
        p_NumJogadorPretas,
        p_CodJogo,
        'Pretas'
    );

    -- Insere o primeiro movimento
    INSERT INTO MOVIMENTO (
        IdJogo,
        IdM,
        Jogada
    )
    VALUES (
        p_CodJogo,
        1,
        p_Jogada
    );

    COMMIT;
END//


DELIMITER ;





DELIMITER //

CREATE PROCEDURE cadastrar_jogo_completo(
    IN p_CodJogo INT,
    IN p_CodSal INT,
    IN p_NumArb INT,
    IN p_NomeCamp VARCHAR(50),
    IN p_EntrVend INT,
    IN p_Ano INT,
    IN p_Mes INT,
    IN p_Dia INT,
    IN p_JogadorBrancas INT,
    IN p_CorBrancas VARCHAR(20),
    IN p_JogadorPretas INT,
    IN p_CorPretas VARCHAR(20),
    IN p_IdM INT,
    IN p_Jogada VARCHAR(255),
    IN p_Comentario VARCHAR(255)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- Cadastra o jogo
    INSERT INTO JOGO (
        CodJogo,
        CodSal,
        NumArb,
        NomeCamp,
        EntrVend,
        Ano,
        Mes,
        Dia
    )
    VALUES (
        p_CodJogo,
        p_CodSal,
        p_NumArb,
        p_NomeCamp,
        p_EntrVend,
        p_Ano,
        p_Mes,
        p_Dia
    );

    -- Cadastra o jogador das brancas
    INSERT INTO JOGADOR_JOGA_JOGO (
        NumJogador,
        CodJogo,
        Cor
    )
    VALUES (
        p_JogadorBrancas,
        p_CodJogo,
        p_CorBrancas
    );

    -- Cadastra o jogador das pretas
    INSERT INTO JOGADOR_JOGA_JOGO (
        NumJogador,
        CodJogo,
        Cor
    )
    VALUES (
        p_JogadorPretas,
        p_CodJogo,
        p_CorPretas
    );

    -- Cadastra o primeiro movimento
    INSERT INTO MOVIMENTO (
        IdJogo,
        IdM,
        Jogada,
        Comentario
    )
    VALUES (
        p_CodJogo,
        p_IdM,
        p_Jogada,
        p_Comentario
    );

    COMMIT;
END//

DELIMITER ;



SHOW TRIGGERS FROM torneio_db;
