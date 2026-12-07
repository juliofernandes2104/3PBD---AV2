-- ============================================================
-- 01_ddl_criacao.sql
-- Modelo Físico (MySQL 8+) - Albergue do Sr. Almeida
-- ============================================================

DROP DATABASE IF EXISTS albergue_almeida;
CREATE DATABASE albergue_almeida
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_unicode_ci;

USE albergue_almeida;

CREATE TABLE cliente (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(120) NOT NULL,
  email VARCHAR(150) NOT NULL UNIQUE,
  documento VARCHAR(30) NOT NULL UNIQUE,
  telefone VARCHAR(20) NOT NULL,
  senha VARCHAR(255) NOT NULL,
  tipo_cliente VARCHAR(20) NOT NULL,
  data_cadastro TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT chk_tipo_cliente CHECK (tipo_cliente IN ('Estudante', 'Turista'))
);

CREATE TABLE quarto (
  id INT AUTO_INCREMENT PRIMARY KEY,
  numero VARCHAR(10) NOT NULL UNIQUE,
  andar INT NOT NULL,
  capacidade INT NOT NULL,
  possui_banheiro BOOLEAN NOT NULL,
  exposicao_sol VARCHAR(40) NOT NULL,
  valor_diaria_vaga DECIMAL(10, 2) NOT NULL,
  ativo BOOLEAN NOT NULL DEFAULT TRUE,
  CONSTRAINT chk_capacidade_quarto CHECK (capacidade IN (4, 8, 12)),
  CONSTRAINT chk_regra_banheiro CHECK (
    (capacidade IN (4, 12) AND possui_banheiro = TRUE) OR
    (capacidade = 8 AND possui_banheiro = FALSE)
  ),
  CONSTRAINT chk_valor_diaria_quarto CHECK (valor_diaria_vaga > 0)
);

CREATE TABLE vaga (
  id INT AUTO_INCREMENT PRIMARY KEY,
  id_quarto INT NOT NULL,
  codigo VARCHAR(15) NOT NULL,
  tipo_cama VARCHAR(40) NOT NULL,
  ativa BOOLEAN NOT NULL DEFAULT TRUE,
  CONSTRAINT fk_vaga_quarto FOREIGN KEY (id_quarto) REFERENCES quarto(id),
  CONSTRAINT uq_vaga_quarto_codigo UNIQUE (id_quarto, codigo)
);

CREATE TABLE caracteristica (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE vaga_caracteristica (
  id_vaga INT NOT NULL,
  id_caracteristica INT NOT NULL,
  PRIMARY KEY (id_vaga, id_caracteristica),
  CONSTRAINT fk_vc_vaga FOREIGN KEY (id_vaga) REFERENCES vaga(id) ON DELETE CASCADE,
  CONSTRAINT fk_vc_caracteristica FOREIGN KEY (id_caracteristica) REFERENCES caracteristica(id) ON DELETE CASCADE
);

CREATE TABLE reserva (
  id INT AUTO_INCREMENT PRIMARY KEY,
  id_cliente INT NOT NULL,
  data_checkin DATE NOT NULL,
  data_checkout DATE NOT NULL,
  quarto_inteiro BOOLEAN NOT NULL DEFAULT FALSE,
  status VARCHAR(20) NOT NULL DEFAULT 'Pendente',
  valor_total DECIMAL(10, 2) NOT NULL,
  data_reserva TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  data_cancelamento TIMESTAMP NULL,
  CONSTRAINT fk_reserva_cliente FOREIGN KEY (id_cliente) REFERENCES cliente(id),
  CONSTRAINT chk_datas_reserva CHECK (data_checkout > data_checkin),
  CONSTRAINT chk_status_reserva CHECK (status IN ('Pendente', 'Confirmada', 'Cancelada', 'Concluída')),
  CONSTRAINT chk_valor_total CHECK (valor_total > 0)
);

CREATE TABLE reserva_vaga (
  id_reserva INT NOT NULL,
  id_vaga INT NOT NULL,
  valor_diaria DECIMAL(10, 2) NOT NULL,
  PRIMARY KEY (id_reserva, id_vaga),
  CONSTRAINT fk_rv_reserva FOREIGN KEY (id_reserva) REFERENCES reserva(id) ON DELETE CASCADE,
  CONSTRAINT fk_rv_vaga FOREIGN KEY (id_vaga) REFERENCES vaga(id),
  CONSTRAINT chk_valor_diaria_rv CHECK (valor_diaria > 0)
);

CREATE TABLE pagamento (
  id INT AUTO_INCREMENT PRIMARY KEY,
  id_reserva INT NOT NULL,
  valor DECIMAL(10, 2) NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'Pendente',
  bandeira_cartao VARCHAR(30) NOT NULL,
  ultimos_4_digitos CHAR(4) NOT NULL,
  codigo_autorizacao VARCHAR(100) UNIQUE,
  data_pagamento TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_pagamento_reserva FOREIGN KEY (id_reserva) REFERENCES reserva(id),
  CONSTRAINT chk_status_pagamento CHECK (status IN ('Pendente', 'Aprovado', 'Recusado', 'Estornado')),
  CONSTRAINT chk_valor_pagamento CHECK (valor > 0)
);

-- ============================================================
-- TRIGGER: Regra de cancelamento (até 3 dias antes do check-in)
-- ============================================================
DELIMITER //
CREATE TRIGGER trg_validar_cancelamento_reserva
BEFORE UPDATE ON reserva
FOR EACH ROW
BEGIN
  IF NEW.status = 'Cancelada' AND OLD.status <> 'Cancelada' THEN
    IF DATEDIFF(OLD.data_checkin, CURDATE()) < 3 THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cancelamento não permitido: prazo mínimo é de 3 dias antes do check-in.';
    END IF;
    SET NEW.data_cancelamento = CURRENT_TIMESTAMP;
  END IF;
END //
DELIMITER ;
