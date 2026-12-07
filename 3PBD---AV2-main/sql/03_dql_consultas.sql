
USE albergue_almeida;

-- 1. SELEÇÃO DE CADA TABELA (Conferência geral)
SELECT * FROM cliente;
SELECT * FROM quarto;
SELECT * FROM vaga;
SELECT * FROM caracteristica;
SELECT * FROM vaga_caracteristica;
SELECT * FROM reserva;
SELECT * FROM reserva_vaga;
SELECT * FROM pagamento;

-- 2. PRINCIPAL FUNCIONALIDADE: Vagas disponíveis em um período
-- Exemplo de busca: check-in 2026-12-15 e check-out 2026-12-20
SELECT
  q.numero AS quarto,
  q.capacidade,
  q.possui_banheiro,
  q.exposicao_sol,
  v.id AS id_vaga,
  v.codigo AS codigo_vaga,
  v.tipo_cama,
  q.valor_diaria_vaga
FROM vaga v
INNER JOIN quarto q ON q.id = v.id_quarto
WHERE q.ativo = TRUE
  AND v.ativa = TRUE
  AND v.id NOT IN (
    SELECT rv.id_vaga
    FROM reserva_vaga rv
    INNER JOIN reserva r ON r.id = rv.id_reserva
    WHERE r.status IN ('Pendente', 'Confirmada')
      AND r.data_checkin < '2026-12-20'
      AND r.data_checkout > '2026-12-15'
  )
ORDER BY q.numero, v.codigo;

-- 3. Listar as peculiaridades (características) de cada vaga
SELECT
  q.numero AS quarto,
  v.codigo AS vaga,
  v.tipo_cama,
  c.nome AS caracteristica
FROM vaga v
INNER JOIN quarto q ON q.id = v.id_quarto
INNER JOIN vaga_caracteristica vc ON vc.id_vaga = v.id
INNER JOIN caracteristica c ON c.id = vc.id_caracteristica
ORDER BY q.numero, v.codigo;

