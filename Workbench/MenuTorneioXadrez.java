import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.Scanner;

public class MenuTorneioXadrez {

    // Configurações de conexão com o MySQL
    private static final String URL = "jdbc:mysql://localhost:3306/torneio_db?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
    private static final String USER = "root";
    private static final String PASSWORD = "123";

    public static void main(String[] args) {
        Scanner scanner = new Scanner(System.in);

        try (Connection conn = DriverManager.getConnection(URL, USER, PASSWORD)) {
            System.out.println("Conectado com sucesso ao banco torneio_db!");

            int opcao = -1;
            while (opcao != 0) {
                exibirMenu();
                String entrada = scanner.nextLine().trim();

                try {
                    opcao = Integer.parseInt(entrada);
                } catch (NumberFormatException e) {
                    System.out.println("\n[Aviso] Digite um numero valido.");
                    continue;
                }

                switch (opcao) {
                    case 1:
                        consulta1HotelMaisJogos(conn);
                        break;
                    case 2:
                        consulta2ArbitrosPorPaisJogador(conn, scanner);
                        break;
                    case 3:
                        consulta3JogadoresAcomodadosNoHotelDoJogo(conn);
                        break;
                    case 4:
                        consulta4ParticipantesJogadoresEArbitros(conn);
                        break;
                    case 5:
                        consulta5ProgramacaoJogos(conn, scanner);
                        break;
                    case 0:
                        System.out.println("\nEncerrando o sistema...");
                        break;
                    default:
                        System.out.println("\n[Aviso] Opcao inexistente.");
                }
            }
        } catch (SQLException e) {
            System.err.println("Erro ao conectar ou executar operacao no banco de dados:");
            System.err.println("Mensagem: " + e.getMessage());
        } finally {
            scanner.close();
        }
    }

    private static void exibirMenu() {
        System.out.println("\n=================================================================");
        System.out.println("         SISTEMA DE GESTAO - CAMPEONATO DE XADREZ (EACH-USP)");
        System.out.println("=================================================================");
        System.out.println("1 - Hotel onde mais jogos foram realizados e quantidade");
        System.out.println("2 - Arbitros (nome e pais) que arbitraram para jogadores do pais [X]");
        System.out.println("3 - Jogadores que jogaram SOMENTE em hoteis onde estavam acomodados");
        System.out.println("4 - Participantes que ja foram jogadores E arbitros (todos campeonatos)");
        System.out.println("5 - Programacao dos jogos (filtro opcional por Hotel [Y] e Camp. [Z])");
        System.out.println("0 - Sair");
        System.out.print("Escolha uma opcao: ");
    }

    // =========================================================================
    // CONSULTA 1: Hotel onde mais jogos foram realizados e quantos foram
    private static void consulta1HotelMaisJogos(Connection conn) throws SQLException {
        String sql =
            "SELECT S.NomeHotel AS Hotel, COUNT(J.CodJogo) AS TotalJogos " +
            "FROM JOGO J " +
            "JOIN SALAO S ON J.CodSal = S.IdSal " +
            "GROUP BY S.NomeHotel " +
            "HAVING COUNT(J.CodJogo) = ( " +
            "    SELECT MAX(QtdJogos) " +
            "    FROM ( " +
            "        SELECT COUNT(J2.CodJogo) AS QtdJogos " +
            "        FROM JOGO J2 " +
            "        JOIN SALAO S2 ON J2.CodSal = S2.IdSal " +
            "        GROUP BY S2.NomeHotel " +
            "    ) AS ContagemPorHotel " +
            ")";

        System.out.println("\n--- CONSULTA 1: HOTEL COM MAIS JOGOS REALIZADOS ---");
        try (PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            System.out.printf("%-30s | %-15s%n", "HOTEL", "TOTAL DE JOGOS");
            System.out.println("--------------------------------------------------");
            boolean encontrou = false;
            while (rs.next()) {
                encontrou = true;
                System.out.printf("%-30s | %-15d%n",
                        rs.getString("Hotel"),
                        rs.getInt("TotalJogos"));
            }
            if (!encontrou) {
                System.out.println("Nenhum jogo cadastrado.");
            }
        }
    }

    // =========================================================================
    // CONSULTA 2: Arbitros que arbitraram para jogadores do pais X (padrao: Brasil)
    private static void consulta2ArbitrosPorPaisJogador(Connection conn, Scanner scanner) throws SQLException {
        System.out.print("\nInforme o parametro X - Pais dos jogadores (Enter para 'Brasil'): ");
        String paisX = scanner.nextLine().trim();
        if (paisX.isEmpty()) {
            paisX = "Brasil";
        }

        String sql =
            "SELECT DISTINCT PA.NumAssoc AS NumArbitro, PA.NomeAssoc AS NomeArbitro, PaisArb.NomePais AS PaisArbitro " +
            "FROM JOGO J " +
            "JOIN ARBITRO A ON J.NumArb = A.NumArb " +
            "JOIN PARTICIPANTE PA ON A.NumArb = PA.NumAssoc " +
            "JOIN PAIS PaisArb ON PA.CodPais = PaisArb.NumPais " +
            "JOIN JOGADOR_JOGA_JOGO JJ ON J.CodJogo = JJ.CodJogo " +
            "JOIN PARTICIPANTE PJ ON JJ.NumJogador = PJ.NumAssoc " +
            "JOIN PAIS PaisJog ON PJ.CodPais = PaisJog.NumPais " +
            "WHERE PaisJog.NomePais = ?";

        System.out.println("\n--- CONSULTA 2: ARBITROS QUE APITARAM PARA JOGADORES DE: " + paisX.toUpperCase() + " ---");
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, paisX);

            try (ResultSet rs = stmt.executeQuery()) {
                System.out.printf("%-10s | %-30s | %-20s%n", "NUM ASSOC", "NOME DO ARBITRO", "PAIS DO ARBITRO");
                System.out.println("------------------------------------------------------------------");
                boolean encontrou = false;
                while (rs.next()) {
                    encontrou = true;
                    System.out.printf("%-10d | %-30s | %-20s%n",
                            rs.getInt("NumArbitro"),
                            rs.getString("NomeArbitro"),
                            rs.getString("PaisArbitro"));
                }
                if (!encontrou) {
                    System.out.println("Nenhum arbitro encontrado para jogadores desse pais.");
                }
            }
        }
    }

    // =========================================================================
    // CONSULTA 3: Jogadores que jogaram SOMENTE em hoteis onde estavam acomodados
    private static void consulta3JogadoresAcomodadosNoHotelDoJogo(Connection conn) throws SQLException {
        String sql =
            "SELECT P.NumAssoc AS NumJogador, P.NomeAssoc AS NomeJogador " +
            "FROM JOGADOR JG " +
            "JOIN PARTICIPANTE P ON JG.NumJogador = P.NumAssoc " +
            "WHERE EXISTS ( " +
            "    SELECT 1 FROM JOGADOR_JOGA_JOGO JJ_EXISTE WHERE JJ_EXISTE.NumJogador = JG.NumJogador " +
            ") " +
            "AND NOT EXISTS ( " +
            "    SELECT 1 " +
            "    FROM JOGADOR_JOGA_JOGO JJ " +
            "    JOIN JOGO J ON JJ.CodJogo = J.CodJogo " +
            "    JOIN SALAO S ON J.CodSal = S.IdSal " +
            "    WHERE JJ.NumJogador = JG.NumJogador " +
            "      AND NOT EXISTS ( " +
            "          SELECT 1 " +
            "          FROM HOTEL_ACOMODA_PARTICIPANTE HAP " +
            "          WHERE HAP.NumAssoc = JG.NumJogador " +
            "            AND HAP.NomeHotel = S.NomeHotel " +
            "      ) " +
            ")";

        System.out.println("\n--- CONSULTA 3: JOGADORES QUE JOGARAM APENAS NOS HOTEIS ONDE SE HOSPEDARAM ---");
        try (PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            System.out.printf("%-10s | %-35s%n", "NUM ASSOC", "NOME DO JOGADOR");
            System.out.println("--------------------------------------------------");
            boolean encontrou = false;
            while (rs.next()) {
                encontrou = true;
                System.out.printf("%-10d | %-35s%n",
                        rs.getInt("NumJogador"),
                        rs.getString("NomeJogador"));
            }
            if (!encontrou) {
                System.out.println("Nenhum jogador atende a esse criterio.");
            }
        }
    }

    // =========================================================================
    // CONSULTA 4: Participantes que foram jogadores e arbitros nos campeonatos
    private static void consulta4ParticipantesJogadoresEArbitros(Connection conn) throws SQLException {
        String sql =
            "SELECT P.NumAssoc, P.NomeAssoc AS NomeParticipante " +
            "FROM PARTICIPANTE P " +
            "JOIN PARTICIPANTE_CAMPEONATO PC ON P.NumAssoc = PC.NumAssoc " +
            "GROUP BY P.NumAssoc, P.NomeAssoc " +
            "HAVING COUNT(DISTINCT PC.TipoParticip) = 2";

        System.out.println("\n--- CONSULTA 4: PARTICIPANTES QUE FORAM JOGADORES E ARBITROS ---");
        try (PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            System.out.printf("%-10s | %-35s%n", "NUM ASSOC", "NOME DO PARTICIPANTE");
            System.out.println("--------------------------------------------------");
            boolean encontrou = false;
            while (rs.next()) {
                encontrou = true;
                System.out.printf("%-10d | %-35s%n",
                        rs.getInt("NumAssoc"),
                        rs.getString("NomeParticipante"));
            }
            if (!encontrou) {
                System.out.println("Nenhum participante encontrado com ambos os papeis.");
            }
        }
    }

    // =========================================================================
    // CONSULTA 5: Programacao dos jogos (filtros opcionais Y = Hotel, Z = Camp.)
    private static void consulta5ProgramacaoJogos(Connection conn, Scanner scanner) throws SQLException {
        System.out.print("\nParametro Y - Filtrar por Hotel (Enter para TODOS): ");
        String hotelY = scanner.nextLine().trim();

        System.out.print("Parametro Z - Filtrar por Campeonato (Enter para TODOS): ");
        String campZ = scanner.nextLine().trim();

        StringBuilder sql = new StringBuilder(
            "SELECT S.NomeHotel AS Hotel, S.IdSal AS Salao, " +
            "       CONCAT(LPAD(J.Dia, 2, '0'), '/', LPAD(J.Mes, 2, '0'), '/', J.Ano) AS DataJogo, " +
            "       J.CodJogo, J.NomeCamp AS Campeonato, " +
            "       PB.NomeAssoc AS Jogador_Brancas, PaisB.NomePais AS Pais_Brancas, " +
            "       PP.NomeAssoc AS Jogador_Pretas, PaisP.NomePais AS Pais_Pretas, " +
            "       PA.NomeAssoc AS Arbitro, PaisA.NomePais AS Pais_Arbitro " +
            "FROM JOGO J " +
            "JOIN SALAO S ON J.CodSal = S.IdSal " +
            "JOIN ARBITRO A ON J.NumArb = A.NumArb " +
            "JOIN PARTICIPANTE PA ON A.NumArb = PA.NumAssoc " +
            "JOIN PAIS PaisA ON PA.CodPais = PaisA.NumPais " +
            "JOIN JOGADOR_JOGA_JOGO JJB ON J.CodJogo = JJB.CodJogo AND JJB.Cor = 'Brancas' " +
            "JOIN PARTICIPANTE PB ON JJB.NumJogador = PB.NumAssoc " +
            "JOIN PAIS PaisB ON PB.CodPais = PaisB.NumPais " +
            "JOIN JOGADOR_JOGA_JOGO JJP ON J.CodJogo = JJP.CodJogo AND JJP.Cor = 'Pretas' " +
            "JOIN PARTICIPANTE PP ON JJP.NumJogador = PP.NumAssoc " +
            "JOIN PAIS PaisP ON PP.CodPais = PaisP.NumPais " +
            "WHERE 1 = 1 "
        );

        if (!hotelY.isEmpty()) {
            sql.append("AND S.NomeHotel LIKE ? ");
        }
        if (!campZ.isEmpty()) {
            sql.append("AND J.NomeCamp LIKE ? ");
        }

        sql.append("ORDER BY S.NomeHotel ASC, J.Ano ASC, J.Mes ASC, J.Dia ASC, S.IdSal ASC");

        System.out.println("\n--- CONSULTA 5: PROGRAMACAO DOS JOGOS POR HOTEL, DATA E SALAO ---");
        try (PreparedStatement stmt = conn.prepareStatement(sql.toString())) {
            int paramIndex = 1;
            if (!hotelY.isEmpty()) {
                stmt.setString(paramIndex++, "%" + hotelY + "%");
            }
            if (!campZ.isEmpty()) {
                stmt.setString(paramIndex++, "%" + campZ + "%");
            }

            try (ResultSet rs = stmt.executeQuery()) {
                boolean encontrou = false;
                while (rs.next()) {
                    encontrou = true;
                    System.out.printf(
                        "Hotel: %-22s | Salao: %-2d | Data: %s | Jogo #%d (%s)%n" +
                        "   -> Brancas: %-20s (%-14s) | Pretas: %-20s (%-14s)%n" +
                        "   -> Arbitro: %-20s (%-14s)%n" +
                        "----------------------------------------------------------------------------------------------------%n",
                        rs.getString("Hotel"),
                        rs.getInt("Salao"),
                        rs.getString("DataJogo"),
                        rs.getInt("CodJogo"),
                        rs.getString("Campeonato"),
                        rs.getString("Jogador_Brancas"),
                        rs.getString("Pais_Brancas"),
                        rs.getString("Jogador_Pretas"),
                        rs.getString("Pais_Pretas"),
                        rs.getString("Arbitro"),
                        rs.getString("Pais_Arbitro")
                    );
                }
                if (!encontrou) {
                    System.out.println("Nenhum jogo encontrado para os filtros informados.");
                }
            }
        }
    }
}
