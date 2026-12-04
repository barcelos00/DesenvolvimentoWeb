-- Execute uma única vez em bancos criados pela versão anterior do SOFTCAR.
USE softcar;

ALTER TABLE usuarios ADD COLUMN regiao VARCHAR(80) NULL;
RENAME TABLE pagamentos TO negociacoes;

ALTER TABLE negociacoes
    DROP FOREIGN KEY fk_pagamentos_usuario,
    DROP FOREIGN KEY fk_pagamentos_veiculo,
    DROP INDEX idx_pagamentos_usuario,
    DROP INDEX idx_pagamentos_veiculo,
    ADD COLUMN nome VARCHAR(120) NOT NULL DEFAULT '' AFTER veiculo_id,
    ADD COLUMN interesse TEXT NULL AFTER nome,
    ADD COLUMN telefone VARCHAR(30) NOT NULL DEFAULT '' AFTER interesse,
    ADD COLUMN email VARCHAR(190) NOT NULL DEFAULT '' AFTER telefone,
    ADD COLUMN regiao VARCHAR(80) NOT NULL DEFAULT 'Não informado' AFTER email,
    MODIFY COLUMN status ENUM(
        'simulado', 'novo', 'em_contato', 'visita_agendada',
        'proposta_enviada', 'concluido', 'cancelado'
    ) NOT NULL DEFAULT 'novo';

UPDATE negociacoes n
JOIN usuarios u ON u.id = n.usuario_id
JOIN veiculos v ON v.id = n.veiculo_id
JOIN marcas m ON m.id = v.marca_id
SET n.nome = u.nome,
    n.email = u.email,
    n.interesse = CONCAT('Interesse no veículo ', m.nome, ' ', v.modelo, '.'),
    n.status = 'novo';

ALTER TABLE negociacoes
    MODIFY COLUMN interesse TEXT NOT NULL,
    MODIFY COLUMN status ENUM(
        'novo', 'em_contato', 'visita_agendada',
        'proposta_enviada', 'concluido', 'cancelado'
    ) NOT NULL DEFAULT 'novo',
    ADD KEY idx_negociacoes_usuario (usuario_id),
    ADD KEY idx_negociacoes_veiculo (veiculo_id),
    ADD KEY idx_negociacoes_status (status),
    ADD CONSTRAINT fk_negociacoes_usuario FOREIGN KEY (usuario_id)
        REFERENCES usuarios (id) ON UPDATE CASCADE ON DELETE RESTRICT,
    ADD CONSTRAINT fk_negociacoes_veiculo FOREIGN KEY (veiculo_id)
        REFERENCES veiculos (id) ON UPDATE CASCADE ON DELETE RESTRICT,
    DROP COLUMN valor,
    DROP COLUMN forma,
    ADD COLUMN atualizado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP;

CREATE TABLE IF NOT EXISTS lojas (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    nome VARCHAR(120) NOT NULL,
    regiao VARCHAR(80) NOT NULL,
    endereco VARCHAR(255) NOT NULL,
    latitude DECIMAL(10, 7) NOT NULL,
    longitude DECIMAL(10, 7) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_lojas_nome (nome)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO lojas (nome, regiao, endereco, latitude, longitude) VALUES
    ('SOFTCAR Asa Sul', 'Asa Sul', 'SCLS 108, Asa Sul, Brasília - DF', -15.8150000, -47.8900000),
    ('SOFTCAR Taguatinga', 'Taguatinga', 'Taguatinga Centro, Brasília - DF', -15.8350000, -48.0550000),
    ('SOFTCAR Gama', 'Gama', 'Setor Central, Gama - DF', -16.0160000, -48.0670000);