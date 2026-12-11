
DROP DATABASE IF EXISTS torneio_db;

CREATE DATABASE IF NOT EXISTS torneio_db;
USE torneio_db;


CREATE TABLE PAIS (
    NumPais INT NOT NULL,
    NomePais VARCHAR(25),
    NumClubes INT,

    PRIMARY KEY (NumPais)
);


CREATE TABLE PARTICIPANTE (
    NumAssoc INT NOT NULL,
    CodPais INT NOT NULL,
    NomeAssoc VARCHAR(100),
    Endereco VARCHAR(50),
    TelContato VARCHAR(20),

    PRIMARY KEY (NumAssoc),

    FOREIGN KEY (CodPais)
        REFERENCES PAIS (NumPais)
);



CREATE TABLE CAMPEONATO (
    NomeCamp VARCHAR(50) NOT NULL,

    PRIMARY KEY (NomeCamp)
);


CREATE TABLE PARTICIPANTE_CAMPEONATO (
    NumAssoc INT NOT NULL,
    NomeCamp VARCHAR(50) NOT NULL,
    TipoParticip VARCHAR(25) NOT NULL,

    PRIMARY KEY (NumAssoc, NomeCamp, TipoParticip),

    FOREIGN KEY (NumAssoc)
        REFERENCES PARTICIPANTE (NumAssoc),

    FOREIGN KEY (NomeCamp)
        REFERENCES CAMPEONATO (NomeCamp),

    CHECK (TipoParticip IN ('Jogador', 'Arbitro'))
);


CREATE TABLE JOGADOR (
    NumJogador INT NOT NULL,
    Nivel INT NOT NULL,

    PRIMARY KEY (NumJogador),

    FOREIGN KEY (NumJogador)
        REFERENCES PARTICIPANTE (NumAssoc),

    CHECK (Nivel BETWEEN 1 AND 10)
);



CREATE TABLE ARBITRO (
    NumArb INT NOT NULL,

    PRIMARY KEY (NumArb),

    FOREIGN KEY (NumArb)
        REFERENCES PARTICIPANTE (NumAssoc)
);



CREATE TABLE HOTEL (
    NomeHotel VARCHAR(50) NOT NULL,
    EndHotel VARCHAR(50),
    Telefone VARCHAR(25),

    PRIMARY KEY (NomeHotel)
);


CREATE TABLE HOTEL_ACOMODA_PARTICIPANTE (
    NumAssoc INT NOT NULL,
    NomeHotel VARCHAR(50) NOT NULL,
    DataEntrada DATE NOT NULL,
    DataSaida DATE,

    PRIMARY KEY (NumAssoc, NomeHotel, DataEntrada),

    FOREIGN KEY (NumAssoc)
        REFERENCES PARTICIPANTE (NumAssoc),

    FOREIGN KEY (NomeHotel)
        REFERENCES HOTEL (NomeHotel),

    CHECK (
        DataSaida IS NULL OR DataEntrada <= DataSaida
    )
);



CREATE TABLE SALAO (
    IdSal INT NOT NULL,
    NomeHotel VARCHAR(50) NOT NULL,
    Capacidade INT,

    PRIMARY KEY (IdSal),

    FOREIGN KEY (NomeHotel)
        REFERENCES HOTEL (NomeHotel),

    CHECK (Capacidade IS NULL OR Capacidade > 0)
);


CREATE TABLE MEDIOSAL (
    IdSal INT NOT NULL,
    Medio VARCHAR(50) NOT NULL,

    PRIMARY KEY (IdSal, Medio),

    FOREIGN KEY (IdSal)
        REFERENCES SALAO (IdSal)
);



CREATE TABLE JOGO (
    CodJogo INT NOT NULL,
    CodSal INT NOT NULL,
    NumArb INT NOT NULL,
    NomeCamp VARCHAR(50) NOT NULL,
    EntrVend INT,
    Ano INT NOT NULL,
    Mes INT NOT NULL,
    Dia INT NOT NULL,

    PRIMARY KEY (CodJogo),

    FOREIGN KEY (CodSal)
        REFERENCES SALAO (IdSal),

    FOREIGN KEY (NumArb)
        REFERENCES ARBITRO (NumArb),

    FOREIGN KEY (NomeCamp)
        REFERENCES CAMPEONATO (NomeCamp),

    -- Um jogo por salao em cada dia
    UNIQUE (CodSal, Ano, Mes, Dia),

    -- Validacao da data
    CHECK (
        Ano >= 1 AND
        Mes BETWEEN 1 AND 12 AND
        Dia >= 1 AND (
            (Mes IN (1, 3, 5, 7, 8, 10, 12) AND Dia <= 31) OR
            (Mes IN (4, 6, 9, 11) AND Dia <= 30) OR
            (Mes = 2 AND (
                Dia <= 28 OR
                (
                    Dia = 29 AND
                    (
                        (Ano % 4 = 0 AND Ano % 100 <> 0)
                        OR Ano % 400 = 0
                    )
                )
            ))
        )
    ),

    CHECK (EntrVend IS NULL OR EntrVend >= 0)
);



CREATE TABLE JOGADOR_JOGA_JOGO (
    NumJogador INT NOT NULL,
    CodJogo INT NOT NULL,
    Cor VARCHAR(20) NOT NULL,

    PRIMARY KEY (NumJogador, CodJogo),

    UNIQUE (CodJogo, Cor),

    CHECK (Cor IN ('Brancas', 'Pretas')),

    FOREIGN KEY (NumJogador)
        REFERENCES JOGADOR (NumJogador),

    FOREIGN KEY (CodJogo)
        REFERENCES JOGO (CodJogo)
);


CREATE TABLE MOVIMENTO (
    IdJogo INT NOT NULL,
    IdM INT NOT NULL,
    Jogada VARCHAR(30) NOT NULL,
    Comentario VARCHAR(255),

    PRIMARY KEY (IdM, IdJogo),

    FOREIGN KEY (IdJogo)
        REFERENCES JOGO (CodJogo),

    CHECK (IdM >= 1)
);
