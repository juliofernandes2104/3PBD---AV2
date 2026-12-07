-- ============================================================
-- 02_dml_carga_dados.sql
-- Carga inicial (INSERT) + Exemplos de UPDATE e DELETE
-- ============================================================

USE albergue_almeida;

-- 1. Clientes (Estudantes e Turistas)
INSERT INTO cliente (nome, email, documento, telefone, senha, tipo_cliente) VALUES
('Lucas Pereira', 'lucas.pereira@email.com', '12345678901', '21999991111', 'hash_senha_1', 'Estudante'),
('Mariana Souza', 'mariana.souza@email.com', '98765432100', '21988882222', 'hash_senha_2', 'Estudante'),
('John Smith', 'john.smith@email.com', 'US99887766', '+1555123456', 'hash_senha_3', 'Turista'),
('Camila Torres', 'camila.torres@email.com', '45678912309', '11977773333', 'hash_senha_4', 'Turista');

-- 2. Quartos (4 c/ banheiro, 8 s/ banheiro, 12 c/ banheiro)
INSERT INTO quarto (numero, andar, capacidade, possui_banheiro, exposicao_sol, valor_diaria_vaga) VALUES
('101', 1, 4, TRUE,  'Sol da manhã', 95.00),
('102', 1, 8, FALSE, 'Não pega sol', 65.00),
('201', 2, 12, TRUE, 'Sol da tarde', 75.00);

-- 3. Vagas
-- Quarto 101 (4 vagas)
INSERT INTO vaga (id_quarto, codigo, tipo_cama) VALUES
(1, 'B1-SUP', 'Beliche superior'),
(1, 'B1-INF', 'Beliche inferior'),
(1, 'B2-SUP', 'Beliche superior'),
(1, 'B2-INF', 'Beliche inferior');

-- Quarto 102 (amostra de vagas do quarto de 8)
INSERT INTO vaga (id_quarto, codigo, tipo_cama) VALUES
(2, 'B1-SUP', 'Beliche superior'),
(2, 'B1-INF', 'Beliche inferior'),
(2, 'B2-SUP', 'Beliche superior'),
(2, 'B2-INF', 'Beliche inferior');

-- Quarto 201 (amostra de vagas do quarto de 12)
INSERT INTO vaga (id_quarto, codigo, tipo_cama) VALUES
(3, 'B1-SUP', 'Beliche superior'),
(3, 'B1-INF', 'Beliche inferior');

-- 4. Características
INSERT INTO caracteristica (nome) VALUES
('Perto da janela'),
('Perto da porta'),
('Tomada individual'),
('Luz de leitura'),
('Armário embaixo da cama');

-- 5. Vaga x Característica
INSERT INTO vaga_caracteristica (id_vaga, id_caracteristica) VALUES
(1, 1), (1, 3),         -- 101 B1-SUP: perto da janela, tomada individual
(2, 1), (2, 3), (2, 5), -- 101 B1-INF: perto da janela, tomada, armário
(3, 2), (3, 4),         -- 101 B2-SUP: perto da porta, luz de leitura
(4, 2), (4, 5),         -- 101 B2-INF: perto da porta, armário
(5, 1), (5, 4),         -- 102 B1-SUP: perto da janela, luz de leitura
(6, 2), (6, 3),         -- 102 B1-INF: perto da porta, tomada
(9, 1), (9, 3), (9, 4); -- 201 B1-SUP: perto da janela, tomada, luz de leitura

-- 6. Reservas (datas futuras para permitir testes de disponibilidade e cancelamento)
INSERT INTO reserva (id_cliente, data_checkin, data_checkout, quarto_inteiro, status, valor_total) VALUES
(1, '2026-12-15', '2026-12-19', FALSE, 'Confirmada', 380.00),
(3, '2026-12-16', '2026-12-20', TRUE,  'Confirmada', 1040.00),
(4, '2026-12-22', '2026-12-25', FALSE, 'Confirmada', 225.00);

-- 7. Reserva x Vaga
INSERT INTO reserva_vaga (id_reserva, id_vaga, valor_diaria) VALUES
(1, 1, 95.00),  -- Lucas -> Vaga 1 (Quarto 101)
(2, 5, 65.00),  -- John -> Vagas 5, 6, 7, 8 (Quarto 102)
(2, 6, 65.00),
(2, 7, 65.00),
(2, 8, 65.00),
(3, 9, 75.00);  -- Camila -> Vaga 9 (Quarto 201)

-- 8. Pagamentos (cartão de crédito)
INSERT INTO pagamento (id_reserva, valor, status, bandeira_cartao, ultimos_4_digitos, codigo_autorizacao) VALUES
(1, 380.00,  'Aprovado', 'Visa',       '4321', 'AUTH-2026-0001'),
(2, 1040.00, 'Recusado', 'Mastercard', '8877', 'AUTH-2026-0002-REC'),
(2, 1040.00, 'Aprovado', 'Mastercard', '9911', 'AUTH-2026-0003'),
(3, 225.00,  'Aprovado', 'Elo',        '1234', 'AUTH-2026-0004');

-- ============================================================
-- EXEMPLOS DE UPDATE
-- ============================================================

-- Atualizar telefone de um cliente
UPDATE cliente
SET telefone = '21999990000'
WHERE id = 1;

-- Reajustar valor da diária do quarto 101 (não altera reservas antigas)
UPDATE quarto
SET valor_diaria_vaga = 105.00
WHERE numero = '101';

-- Cancelar reserva 3 (dispara a Trigger e preenche data_cancelamento)
UPDATE reserva
SET status = 'Cancelada'
WHERE id = 3;

-- Estornar pagamento da reserva cancelada
UPDATE pagamento
SET status = 'Estornado'
WHERE id_reserva = 3 AND status = 'Aprovado';

-- ============================================================
-- EXEMPLOS DE DELETE
-- ============================================================

-- Remover uma característica associada a uma vaga
DELETE FROM vaga_caracteristica
WHERE id_vaga = 1 AND id_caracteristica = 3;

-- Excluir um cliente sem reservas (Mariana Souza, id = 2)
DELETE FROM cliente
WHERE id = 2;
