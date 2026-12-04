-- Cria o banco e seleciona-o para os comandos seguintes.
CREATE DATABASE IF NOT EXISTS softcar
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE softcar;

-- Contas do sistema. O e-mail não pode se repetir.
CREATE TABLE IF NOT EXISTS usuarios (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    nome VARCHAR(120) NOT NULL,
    email VARCHAR(190) NOT NULL,
    senha_hash VARCHAR(255) NOT NULL,
    perfil ENUM('cliente', 'admin') NOT NULL DEFAULT 'cliente',
    regiao VARCHAR(80) NULL,
    criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    atualizado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_usuarios_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tabelas de apoio usadas pelo catálogo.
CREATE TABLE IF NOT EXISTS marcas (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    nome VARCHAR(80) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_marcas_nome (nome)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Categorias dos veículos, como esportivos e hatches.
CREATE TABLE IF NOT EXISTS categorias (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    nome VARCHAR(80) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_categorias_nome (nome)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Cada veículo pertence a uma marca e a uma categoria.
CREATE TABLE IF NOT EXISTS veiculos (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    marca_id INT UNSIGNED NOT NULL,
    categoria_id INT UNSIGNED NOT NULL,
    modelo VARCHAR(120) NOT NULL,
    descricao TEXT NOT NULL,
    motor VARCHAR(100) NOT NULL,
    aceleracao_0_100 DECIMAL(4, 1) NULL,
    preco DECIMAL(12, 2) NOT NULL,
    quilometragem INT UNSIGNED NOT NULL DEFAULT 0,
    ano SMALLINT UNSIGNED NOT NULL,
    disponibilidade ENUM('disponivel', 'indisponivel') NOT NULL DEFAULT 'disponivel',
    imagem VARCHAR(2048) NULL,
    link_oficial VARCHAR(500) NULL,
    criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    atualizado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_veiculos_marca_modelo (marca_id, modelo),
    KEY idx_veiculos_categoria (categoria_id),
    CONSTRAINT fk_veiculos_marca FOREIGN KEY (marca_id)
        REFERENCES marcas (id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_veiculos_categoria FOREIGN KEY (categoria_id)
        REFERENCES categorias (id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Mantém compatibilidade com bancos criados por versões anteriores.
ALTER TABLE veiculos MODIFY imagem VARCHAR(2048) NULL;

-- Registra o contato de clientes interessados em veículos.
CREATE TABLE IF NOT EXISTS negociacoes (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    usuario_id BIGINT UNSIGNED NOT NULL,
    veiculo_id BIGINT UNSIGNED NOT NULL,
    nome VARCHAR(120) NOT NULL,
    interesse TEXT NOT NULL,
    telefone VARCHAR(30) NOT NULL,
    email VARCHAR(190) NOT NULL,
    regiao VARCHAR(80) NOT NULL,
    status ENUM('novo', 'em_contato', 'visita_agendada', 'proposta_enviada', 'concluido', 'cancelado') NOT NULL DEFAULT 'novo',
    criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    atualizado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_negociacoes_usuario (usuario_id),
    KEY idx_negociacoes_veiculo (veiculo_id),
    KEY idx_negociacoes_status (status),
    CONSTRAINT fk_negociacoes_usuario FOREIGN KEY (usuario_id)
        REFERENCES usuarios (id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_negociacoes_veiculo FOREIGN KEY (veiculo_id)
        REFERENCES veiculos (id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Lojas demonstrativas no DF e entorno. Coordenadas servem para estimar proximidade.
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

-- Dados básicos para preencher as listas de marca e categoria.
INSERT IGNORE INTO marcas (nome) VALUES
    ('BMW'), ('Porsche'), ('Ferrari'), ('Mercedes-Benz'), ('Honda'),
    ('Maserati'), ('Audi'), ('Fiat'), ('Ford'), ('Peugeot'), ('Renault');

INSERT IGNORE INTO categorias (nome) VALUES
    ('Esportivos'), ('Premium'), ('Hatches'), ('Sedãs'), ('Usados');

-- Veículos de exemplo. Os JOINs encontram os IDs da marca e da categoria.
INSERT INTO veiculos (
    marca_id, categoria_id, modelo, descricao, motor, aceleracao_0_100,
    preco, quilometragem, ano, disponibilidade, imagem, link_oficial
)
SELECT m.id, c.id, 'M2', 'Cupê esportivo com motor potente e tecnologia de condução.',
       '3.0 TwinPower Turbo', 4.1, 620000.00, 18500, 2025, 'disponivel',
       'https://images.unsplash.com/photo-1492144534655-ae79c964c9d7?auto=format&fit=crop&w=1200&q=80',
       'https://www.bmw.com.br/'
FROM marcas m
JOIN categorias c ON c.nome = 'Esportivos'
WHERE m.nome = 'BMW'

ON DUPLICATE KEY UPDATE imagem = VALUES(imagem);

INSERT INTO veiculos (
    marca_id, categoria_id, modelo, descricao, motor, aceleracao_0_100,
    preco, quilometragem, ano, disponibilidade, imagem, link_oficial
)
SELECT m.id, c.id, 'Taycan', 'Esportivo elétrico com foco em desempenho e conforto.',
       'Elétrico', 2.8, 850000.00, 12300, 2025, 'disponivel',
       'https://images.unsplash.com/photo-1511919884226-fd3cad34687c?auto=format&fit=crop&w=1200&q=80',
       'https://www.porsche.com/brazil/pt/'
FROM marcas m
JOIN categorias c ON c.nome = 'Premium'
WHERE m.nome = 'Porsche'

ON DUPLICATE KEY UPDATE imagem = VALUES(imagem);

INSERT INTO veiculos (
    marca_id, categoria_id, modelo, descricao, motor, aceleracao_0_100,
    preco, quilometragem, ano, disponibilidade, imagem, link_oficial
)
SELECT m.id, c.id, '911 GT3', 'Esportivo de alto desempenho inspirado em carros de pista.',
       '4.0 Boxer', 3.2, 2450000.00, 8700, 2026, 'disponivel',
       'https://images.unsplash.com/photo-1503376780353-7e6692767b70?auto=format&fit=crop&w=1200&q=80',
       'https://www.porsche.com/brazil/pt/'
FROM marcas m
JOIN categorias c ON c.nome = 'Esportivos'
WHERE m.nome = 'Porsche'

ON DUPLICATE KEY UPDATE imagem = VALUES(imagem);

INSERT INTO veiculos (
    marca_id, categoria_id, modelo, descricao, motor, aceleracao_0_100,
    preco, quilometragem, ano, disponibilidade, imagem, link_oficial
)
SELECT m.id, c.id, 'Civic Type R', 'Hatch esportivo com motor turbo e câmbio manual.',
       '2.0 Turbo', 5.4, 429900.00, 8500, 2025, 'disponivel',
       'https://images.unsplash.com/photo-1552519507-da3b142c6e3d?auto=format&fit=crop&w=1200&q=80',
       'https://www.honda.com.br/automoveis/'
FROM marcas m
JOIN categorias c ON c.nome = 'Hatches'
WHERE m.nome = 'Honda'

ON DUPLICATE KEY UPDATE imagem = VALUES(imagem);

INSERT INTO veiculos (
    marca_id, categoria_id, modelo, descricao, motor, aceleracao_0_100,
    preco, quilometragem, ano, disponibilidade, imagem, link_oficial
)
SELECT m.id, c.id, 'Palio Attractive 1.0', 'Hatch compacto econômico para uso urbano.',
       '1.0 Flex', 14.5, 35000.00, 72400, 2016, 'disponivel',
       'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?auto=format&fit=crop&w=1200&q=80',
       'https://www.fiat.com.br/'
FROM marcas m
JOIN categorias c ON c.nome = 'Usados'
WHERE m.nome = 'Fiat'

ON DUPLICATE KEY UPDATE imagem = VALUES(imagem);
