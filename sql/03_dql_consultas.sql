-- ============================================================
-- 03_dql_consultas.sql
-- Consultas (SELECT) do Minimundo - Albergue do Sr. Almeida
-- ============================================================

USE albergue_almeida;

-- ------------------------------------------------------------
-- 1. Listar vagas DISPONÍVEIS em um período (2026-12-15 a 2026-12-20)
-- ------------------------------------------------------------
SELECT
  q.numero AS quarto,
  q.capacidade,
  IF(q.possui_banheiro, 'Com banheiro', 'Sem banheiro') AS banheiro,
  q.exposicao_sol,
  v.id AS id_vaga,
  v.codigo AS codigo_vaga,
  v.tipo_cama,
  q.valor_diaria_vaga,
  GROUP_CONCAT(c.nome SEPARATOR ', ') AS caracteristicas
FROM vaga v
JOIN quarto q ON q.id = v.id_quarto
LEFT JOIN vaga_caracteristica vc ON vc.id_vaga = v.id
LEFT JOIN caracteristica c ON c.id = vc.id_caracteristica
WHERE q.ativo = TRUE
  AND v.ativa = TRUE
  AND v.id NOT IN (
    SELECT rv.id_vaga
    FROM reserva_vaga rv
    JOIN reserva r ON r.id = rv.id_reserva
    WHERE r.status IN ('Pendente', 'Confirmada')
      AND r.data_checkin < '2026-12-20'
      AND r.data_checkout > '2026-12-15'
  )
GROUP BY v.id, q.numero, q.capacidade, q.possui_banheiro, q.exposicao_sol, v.codigo, v.tipo_cama, q.valor_diaria_vaga
ORDER BY q.numero, v.codigo;

-- ------------------------------------------------------------
-- 2. Listar vagas RESERVADAS (ocupadas) em um período (2026-12-15 a 2026-12-20)
-- ------------------------------------------------------------
SELECT
  r.id AS id_reserva,
  cli.nome AS cliente,
  cli.tipo_cliente,
  q.numero AS quarto,
  v.codigo AS vaga,
  r.data_checkin,
  r.data_checkout,
  DATEDIFF(r.data_checkout, r.data_checkin) AS qtd_diarias,
  r.quarto_inteiro,
  r.status
FROM reserva r
JOIN cliente cli ON cli.id = r.id_cliente
JOIN reserva_vaga rv ON rv.id_reserva = r.id
JOIN vaga v ON v.id = rv.id_vaga
JOIN quarto q ON q.id = v.id_quarto
WHERE r.status IN ('Pendente', 'Confirmada')
  AND r.data_checkin < '2026-12-20'
  AND r.data_checkout > '2026-12-15'
ORDER BY r.data_checkin, q.numero, v.codigo;

-- ------------------------------------------------------------
-- 3. Listar QUARTOS INTEIROS disponíveis em um período (2026-12-15 a 2026-12-20)
-- ------------------------------------------------------------
SELECT
  q.id,
  q.numero,
  q.capacidade,
  IF(q.possui_banheiro, 'Com banheiro', 'Sem banheiro') AS banheiro,
  q.exposicao_sol,
  q.valor_diaria_vaga,
  (q.capacidade * q.valor_diaria_vaga) AS valor_diaria_quarto_inteiro
FROM quarto q
WHERE q.ativo = TRUE
  AND NOT EXISTS (
    SELECT 1
    FROM vaga v
    JOIN reserva_vaga rv ON rv.id_vaga = v.id
    JOIN reserva r ON r.id = rv.id_reserva
    WHERE v.id_quarto = q.id
      AND r.status IN ('Pendente', 'Confirmada')
      AND r.data_checkin < '2026-12-20'
      AND r.data_checkout > '2026-12-15'
  );

-- ------------------------------------------------------------
-- 4. Consultas gerais de conferência
-- ------------------------------------------------------------

-- Todos os clientes
SELECT * FROM cliente;

-- Todos os quartos e suas vagas
SELECT q.numero, q.capacidade, q.possui_banheiro, v.codigo, v.tipo_cama
FROM quarto q
JOIN vaga v ON v.id_quarto = q.id
ORDER BY q.numero, v.codigo;

-- Histórico de pagamentos por reserva
SELECT
  r.id AS id_reserva,
  c.nome AS cliente,
  p.valor,
  p.bandeira_cartao,
  p.ultimos_4_digitos,
  p.status AS status_pagamento,
  p.data_pagamento
FROM pagamento p
JOIN reserva r ON r.id = p.id_reserva
JOIN cliente c ON c.id = r.id_cliente
ORDER BY p.data_pagamento DESC;
