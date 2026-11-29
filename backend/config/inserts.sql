USE softcar;

-- Aumenta o espaço da coluna de imagem em bancos antigos.
ALTER TABLE veiculos MODIFY imagem VARCHAR(2048) NULL;

-- Corrige caminhos de imagens usados por versões antigas do projeto.
UPDATE veiculos v
JOIN marcas m ON m.id = v.marca_id
SET v.imagem = CASE
    WHEN m.nome = 'BMW' AND v.modelo = 'M2' THEN
        'https://images.unsplash.com/photo-1492144534655-ae79c964c9d7?auto=format&fit=crop&w=1200&q=80'
    WHEN m.nome = 'Porsche' AND v.modelo = 'Taycan' THEN
        'https://images.unsplash.com/photo-1511919884226-fd3cad34687c?auto=format&fit=crop&w=1200&q=80'
    WHEN m.nome = 'Porsche' AND v.modelo = '911 GT3' THEN
        'https://images.unsplash.com/photo-1503376780353-7e6692767b70?auto=format&fit=crop&w=1200&q=80'
    WHEN m.nome = 'Honda' AND v.modelo = 'Civic Type R' THEN
        'https://images.unsplash.com/photo-1552519507-da3b142c6e3d?auto=format&fit=crop&w=1200&q=80'
    WHEN m.nome = 'Fiat' AND v.modelo = 'Palio Attractive 1.0' THEN
        'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?auto=format&fit=crop&w=1200&q=80'
    ELSE NULL
END
WHERE v.imagem LIKE 'imagens/imagens_ex/%';

-- Garante que as marcas e categorias necessárias existam.
INSERT IGNORE INTO marcas (nome) VALUES
    ('Porsche'), ('Ford'), ('Chevrolet'), ('Fiat'), ('Volkswagen');

INSERT IGNORE INTO categorias (nome) VALUES
    ('Esportivos'), ('Hatches'), ('Usados');

-- Cada bloco abaixo cadastra um carro.
-- O JOIN busca os IDs da marca e da categoria pelo nome.
-- Em caso de modelo repetido, os dados são atualizados.
INSERT INTO veiculos (
    marca_id, categoria_id, modelo, descricao, motor, aceleracao_0_100,
    preco, quilometragem, ano, disponibilidade, imagem, link_oficial
)
SELECT m.id, c.id, '911 Carrera', 'Cupê esportivo de alto desempenho.',
       '3.0 Boxer biturbo', 4.1, 950000.00, 8500, 2024, 'disponivel',
       'https://images.unsplash.com/photo-1503376780353-7e6692767b70?auto=format&fit=crop&w=1200&q=80',
       'https://www.porsche.com/brazil/pt/'
FROM marcas m
JOIN categorias c ON c.nome = 'Esportivos'
WHERE m.nome = 'Porsche'
ON DUPLICATE KEY UPDATE
    categoria_id = VALUES(categoria_id),
    descricao = VALUES(descricao),
    motor = VALUES(motor),
    aceleracao_0_100 = VALUES(aceleracao_0_100),
    preco = VALUES(preco),
    quilometragem = VALUES(quilometragem),
    ano = VALUES(ano),
    disponibilidade = VALUES(disponibilidade),
    imagem = VALUES(imagem),
    link_oficial = VALUES(link_oficial);

INSERT INTO veiculos (
    marca_id, categoria_id, modelo, descricao, motor, aceleracao_0_100,
    preco, quilometragem, ano, disponibilidade, imagem, link_oficial
)
SELECT m.id, c.id, 'Mustang GT', 'Cupê esportivo com motor V8.',
       '5.0 V8', 4.3, 520000.00, 12000, 2024, 'disponivel',
       'https://images.unsplash.com/photo-1552519507-da3b142c6e3d?auto=format&fit=crop&w=1200&q=80',
       'https://www.ford.com.br/'
FROM marcas m
JOIN categorias c ON c.nome = 'Esportivos'
WHERE m.nome = 'Ford'
ON DUPLICATE KEY UPDATE
    categoria_id = VALUES(categoria_id),
    descricao = VALUES(descricao),
    motor = VALUES(motor),
    aceleracao_0_100 = VALUES(aceleracao_0_100),
    preco = VALUES(preco),
    quilometragem = VALUES(quilometragem),
    ano = VALUES(ano),
    disponibilidade = VALUES(disponibilidade),
    imagem = VALUES(imagem),
    link_oficial = VALUES(link_oficial);

INSERT INTO veiculos (
    marca_id, categoria_id, modelo, descricao, motor, aceleracao_0_100,
    preco, quilometragem, ano, disponibilidade, imagem, link_oficial
)
SELECT m.id, c.id, 'Camaro SS', 'Esportivo com motor V8 e desempenho elevado.',
       '6.2 V8', 4.0, 480000.00, 15000, 2023, 'disponivel',
       'https://images.unsplash.com/photo-1492144534655-ae79c964c9d7?auto=format&fit=crop&w=1200&q=80',
       'https://www.chevrolet.com.br/'
FROM marcas m
JOIN categorias c ON c.nome = 'Esportivos'
WHERE m.nome = 'Chevrolet'
ON DUPLICATE KEY UPDATE
    categoria_id = VALUES(categoria_id),
    descricao = VALUES(descricao),
    motor = VALUES(motor),
    aceleracao_0_100 = VALUES(aceleracao_0_100),
    preco = VALUES(preco),
    quilometragem = VALUES(quilometragem),
    ano = VALUES(ano),
    disponibilidade = VALUES(disponibilidade),
    imagem = VALUES(imagem),
    link_oficial = VALUES(link_oficial);

INSERT INTO veiculos (
    marca_id, categoria_id, modelo, descricao, motor, aceleracao_0_100,
    preco, quilometragem, ano, disponibilidade, imagem, link_oficial
)
SELECT m.id, c.id, 'Uno 1.0', 'Carro compacto popular para uso urbano.',
       '1.0 Flex', 14.0, 35000.00, 72000, 2016, 'disponivel',
       'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?auto=format&fit=crop&w=1200&q=80',
       'https://www.fiat.com.br/'
FROM marcas m
JOIN categorias c ON c.nome = 'Usados'
WHERE m.nome = 'Fiat'
ON DUPLICATE KEY UPDATE
    categoria_id = VALUES(categoria_id),
    descricao = VALUES(descricao),
    motor = VALUES(motor),
    aceleracao_0_100 = VALUES(aceleracao_0_100),
    preco = VALUES(preco),
    quilometragem = VALUES(quilometragem),
    ano = VALUES(ano),
    disponibilidade = VALUES(disponibilidade),
    imagem = VALUES(imagem),
    link_oficial = VALUES(link_oficial);

INSERT INTO veiculos (
    marca_id, categoria_id, modelo, descricao, motor, aceleracao_0_100,
    preco, quilometragem, ano, disponibilidade, imagem, link_oficial
)
SELECT m.id, c.id, 'Gol 1.0', 'Hatch compacto, econômico e versátil.',
       '1.0 Flex', 13.0, 55000.00, 48000, 2022, 'disponivel',
       'https://images.unsplash.com/photo-1533473359331-0135ef1b58bf?auto=format&fit=crop&w=1200&q=80',
       'https://www.vw.com.br/'
FROM marcas m
JOIN categorias c ON c.nome = 'Hatches'
WHERE m.nome = 'Volkswagen'
ON DUPLICATE KEY UPDATE
    categoria_id = VALUES(categoria_id),
    descricao = VALUES(descricao),
    motor = VALUES(motor),
    aceleracao_0_100 = VALUES(aceleracao_0_100),
    preco = VALUES(preco),
    quilometragem = VALUES(quilometragem),
    ano = VALUES(ano),
    disponibilidade = VALUES(disponibilidade),
    imagem = VALUES(imagem),
    link_oficial = VALUES(link_oficial);

INSERT INTO veiculos (
    marca_id, categoria_id, modelo, descricao, motor, aceleracao_0_100,
    preco, quilometragem, ano, disponibilidade, imagem, link_oficial
)
SELECT m.id, c.id, 'Onix LT', 'Hatch compacto para uso diário.',
       '1.0 Turbo Flex', 10.5, 90000.00, 18000, 2024, 'disponivel',
       'https://images.unsplash.com/photo-1511919884226-fd3cad34687c?auto=format&fit=crop&w=1200&q=80',
       'https://www.chevrolet.com.br/'
FROM marcas m
JOIN categorias c ON c.nome = 'Hatches'
WHERE m.nome = 'Chevrolet'
ON DUPLICATE KEY UPDATE
    categoria_id = VALUES(categoria_id),
    descricao = VALUES(descricao),
    motor = VALUES(motor),
    aceleracao_0_100 = VALUES(aceleracao_0_100),
    preco = VALUES(preco),
    quilometragem = VALUES(quilometragem),
    ano = VALUES(ano),
    disponibilidade = VALUES(disponibilidade),
    imagem = VALUES(imagem),
    link_oficial = VALUES(link_oficial);
