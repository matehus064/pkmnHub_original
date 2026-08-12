CREATE DATABASE IF NOT EXISTS pkmnhub;

USE pkmnhub;

CREATE TABLE foto_perfil (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(45) NOT NULL
);

INSERT INTO foto_perfil (nome) VALUES ('May'), ('Dawn'), ('Lyra'), ('Hilda'), ('Rosa'), ('Selene');

CREATE TABLE usuario (
    id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(45) NOT NULL UNIQUE,
    email VARCHAR(65) NOT NULL UNIQUE,
    senha VARCHAR(255),
    data_cadastro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fk_fotoPerfil INT,
    CONSTRAINT fk_usuario_foto FOREIGN KEY (fk_fotoPerfil) 
        REFERENCES foto_perfil(id)
);

CREATE TABLE base_cards (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nome_pokemon VARCHAR(45) NOT NULL,
    tipo VARCHAR(20),
    set_nome VARCHAR(45),
    raridade VARCHAR(35),
    numero_set VARCHAR(10),
    url_imagem VARCHAR(255),
    CONSTRAINT chk_raridade CHECK (raridade IN (
        "ACE SPEC Rare",
        "Amazing Rare",
        "Black White Rare",
        "Classic Collection",
        "Common",
        "Double Rare",
        "Hyper Rare",
        "Illustration Rare",
        "LEGEND",
        "MEGA_ATTACK_RARE",
        "Mega Hyper Rare",
        "Promo",
        "Radiant Rare",
        "Rare",
        "Rare ACE",
        "Rare BREAK",
        "Rare Holo",
        "Rare Holo EX",
        "Rare Holo GX",
        "Rare Holo LV.X",
        "Rare Holo Star",
        "Rare Holo V",
        "Rare Holo VMAX",
        "Rare Holo VSTAR",
        "Rare Prime",
        "Rare Prism Star",
        "Rare Rainbow",
        "Rare Secret",
        "Rare Shining",
        "Rare Shiny",
        "Rare Shiny GX",
        "Rare Ultra",
        "Shiny Rare",
        "Shiny Ultra Rare",
        "Special Illustration Rare",
        "Trainer Gallery Rare Holo",
        "Ultra Rare",
        "Uncommon"
    ))
);

CREATE TABLE colecao (
    fk_usuario INT,
    fk_carta INT,
    quantidade INT DEFAULT 1,
    preco_compra DECIMAL(10, 2),
    preco_ligaPkmn DECIMAL(10, 2),
    data_adicao DATE DEFAULT (CURRENT_DATE),
    PRIMARY KEY (fk_usuario, fk_carta),
    CONSTRAINT fk_colecao_usuario FOREIGN KEY (fk_usuario) 
        REFERENCES usuario(id) ON DELETE CASCADE,
    CONSTRAINT fk_colecao_carta FOREIGN KEY (fk_carta) 
        REFERENCES base_cards(id)
);

CREATE TABLE transacoes (
    id INT PRIMARY KEY AUTO_INCREMENT,
    fk_usuario INT,
    fk_carta INT,
    tipo_movimentacao ENUM('compra', 'venda', 'troca'),
    valor_transacao DECIMAL(10, 2),
    preco_ligaPkmn DECIMAL(10, 2),
    data_movimento DATE DEFAULT (CURRENT_DATE), 
    FOREIGN KEY (fk_usuario) REFERENCES usuario(id) ON DELETE CASCADE, 
    FOREIGN KEY (fk_carta) REFERENCES base_cards(id)
);

CREATE TABLE snapshots_colecao (
    id INT PRIMARY KEY AUTO_INCREMENT,
    fk_usuario INT,
    valor_total DECIMAL(10, 2),
    data_snapshot DATE DEFAULT (CURRENT_DATE),
    FOREIGN KEY (fk_usuario) REFERENCES usuario(id) ON DELETE CASCADE
);

SELECT id, nome_pokemon, numero_set FROM base_cards
    WHERE nome_pokemon = '${nomePokemon}' AND numero_set = '${numeroSet}';

INSERT INTO base_cards (nome_pokemon, tipo, set_nome, raridade, numero_set, url_imagem) 
    VALUES ('${nomePokemon}', '${tipoPokemon}', '${nomeSet}', '${raridadePokemon}', '${numeroSet}', '${urlCarta}');

INSERT INTO colecao (fk_usuario, fk_carta, quantidade, preco_compra, preco_ligaPkmn) 
    VALUES ('${usuario}', '${carta}', '${quantidade}', '${precoCompra}', '${precoLigaPkmn}');

SELECT SUM(c.preco_ligaPkmn * c.quantidade) AS valor_total_colecao FROM colecao c 
    INNER JOIN usuario u 
    ON u.id = c.fk_usuario 
    WHERE c.fk_usuario = '${usuario}';

SELECT SUM(c.preco_compra * c.quantidade) AS valor_total_compra FROM colecao c 
    INNER JOIN usuario u 
    ON u.id = c.fk_usuario 
    WHERE c.fk_usuario = '${usuario}';

SELECT SUM(quantidade) AS total_cartas_fisicas FROM colecao 
    WHERE fk_usuario = '${usuario}';

SELECT b.nome_pokemon, b.set_nome, b.url_imagem, c.preco_ligaPkmn 
    FROM colecao AS c JOIN base_cards AS b 
    ON c.fk_carta = b.id 
    WHERE c.fk_usuario = '${usuario}' 
    ORDER BY c.preco_ligaPkmn DESC LIMIT 1;

INSERT INTO snapshots_colecao (fk_usuario, valor_total) 
    VALUES ('${usuario}', '${valorTotal}');

SELECT data_snapshot, valor_total FROM snapshots_colecao 
    WHERE fk_usuario = '${usuario}' 
        AND data_snapshot >= DATE_SUB(NOW(), INTERVAL ${intervalo}) 
        AND id IN (
            SELECT MAX(id) FROM snapshots_colecao 
            WHERE fk_usuario = '${usuario}' 
            GROUP BY data_snapshot
        )
    ORDER BY data_snapshot ASC;

SELECT b.url_imagem, b.nome_pokemon, b.set_nome, b.numero_set, c.quantidade, c.preco_compra, c.preco_ligaPkmn from base_cards b 
    INNER JOIN colecao c 
    ON c.fk_carta = b.id 
    INNER JOIN usuario u 
    ON c.fk_usuario = u.id 
    WHERE u.id = '${usuario}';

SELECT fk_usuario, fk_carta, quantidade, preco_compra, preco_ligaPkmn, data_adicao FROM colecao c 
    INNER JOIN base_cards bc 
    ON c.fk_carta = bc.id 
    WHERE fk_usuario = '${usuario}' AND bc.nome_pokemon = '${nomePokemon}' AND bc.numero_set = '${numeroSet}';

UPDATE colecao 
    SET quantidade = quantidade - '${quantidade}' 
    WHERE fk_usuario = '${usuario}' AND fk_carta = '${carta}';

DELETE FROM colecao 
    WHERE fk_usuario = '${usuario}' AND fk_carta = '${carta}';

INSERT INTO transacoes (fk_usuario, fk_carta, tipo_movimentacao, valor_transacao, preco_ligaPkmn) 
    VALUES ('${usuario}', '${carta}', '${tipoMovimentacao}', '${valorVenda}', '${precoLigaPkmn}');

SELECT SUM(valor_transacao) AS total_investido FROM transacoes 
    WHERE fk_usuario = '${usuario}' AND tipo_movimentacao = 'compra';

SELECT SUM(valor_transacao) AS total_retorno FROM transacoes 
    WHERE fk_usuario = '${usuario}' AND tipo_movimentacao = 'venda';

SELECT data_adicao, SUM(preco_ligaPkmn * quantidade) AS valor_total FROM colecao 
    WHERE fk_usuario = '${usuario}' AND data_adicao >= DATE_SUB(NOW(), INTERVAL ${intervalo}) 
    GROUP BY data_adicao 
    ORDER BY data_adicao;