
CREATE DATABASE IF NOT EXISTS laboratorio;
USE laboratorio;

-- Tabela Cliente
CREATE TABLE clientes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(64) NOT NULL,
    email VARCHAR(64) NOT NULL UNIQUE,
    telefone VARCHAR(16) NOT NULL,
    categoria VARCHAR(15) NOT NULL
);

-- Tabela Máquinas
CREATE TABLE maquinas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    marca VARCHAR(64) NOT NULL,
    modelo VARCHAR(64) NOT NULL,
    tecnologia_impressao VARCHAR(20) NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 
);

-- Tabela Materiais
CREATE TABLE materiais (
    codigo_material INT AUTO_INCREMENT PRIMARY KEY,
    tipo_polimero VARCHAR(50) NOT NULL,
    cor_predominante VARCHAR(15) NOT NULL,
    quantidade_atual INT NOT NULL,
    unidade_medida VARCHAR(5) NOT NULL
);

-- Tabela Pedidos
CREATE TABLE pedidos (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    id_maquina INT NOT NULL,
    codigo_material INT NULL,
    data_solicitacao DATE,
    nome_arquivo VARCHAR(255) NOT NULL,
    tempo_estimado_minutos INT NOT NULL CHECK (tempo_estimado_minutos > 0),
    peso_estimado DECIMAL(10,2) NOT NULL CHECK (peso_estimado > 0),
    status_pedido VARCHAR(30) NOT NULL,
    CONSTRAINT fk_pedido_cliente FOREIGN KEY (id_cliente) REFERENCES cliente(id),
    CONSTRAINT fk_pedido_maquina FOREIGN KEY (id_maquina) REFERENCES maquinas(id),
    CONSTRAINT fk_pedido_material FOREIGN KEY (codigo_material) REFERENCES materiais(codigo_material)
);

-- Tabela Manutenções
CREATE TABLE manutencoes (
    id_manutencao INT AUTO_INCREMENT PRIMARY KEY,
    id_maquina INT NOT NULL,
    data_manutencao DATE NOT NULL,
    descricao_servico TEXT NOT NULL,
    custo DECIMAL(10,2) NOT NULL CHECK (custo >= 0),
    tipo_manutencao VARCHAR NOT NULL,
    CONSTRAINT fk_manutencao_maquina FOREIGN KEY (id_maquina) REFERENCES maquinas(id)
);

USE laboratorio;

-- 1. Inserção de 5 Clientes
INSERT INTO clientes (nome, email, telefone, categoria) VALUES
('Ana Clara Souza', 'ana.souza@aluno.edu.br', '(21) 99111-2222', 'Aluno'),
('Carlos Eduardo Lima', 'carlos.lima@aluno.edu.br', '(21) 99222-3333', 'Aluno'),
('Prof. Dr. Marcos Pereira', 'marcos.pereira@prof.edu.br', '(21) 99333-4444', 'Professor'),
('Juliana Mendes', 'juliana.mendes@empresa.com', '(21) 99444-5555', 'Cliente Externo'),
('Lucas Rocha', 'lucas.rocha@aluno.edu.br', '(21) 99555-6666', 'Aluno');

-- 2. Inserção de 3 Máquinas (IDs gerados automaticamente: 1, 2 e 3)
INSERT INTO maquinas (marca, modelo, tecnologia_impressao, status) VALUES
('Creality', 'Ender 3 V2', 'FDM', 'Operando'),
('Bambu Lab', 'X1 Carbon', 'FDM', 'Operando'),
('Anycubic', 'Photon Mono X', 'SLA/Resina', 'Disponível');

-- 3. Inserção de 5 Tipos de Materiais (respeitando VARCHAR(15) e VARCHAR(5))
INSERT INTO materiais (tipo_polimero, cor_predominante, quantidade_atual, unidade_medida) VALUES
('PLA', 'Preto', 1500, 'g'),
('PLA', 'Branco', 850, 'g'),
('ABS', 'Vermelho', 1200, 'g'),
('PETG', 'Azul', 2000, 'g'),
('Resina Padrão', 'Cinza', 5000, 'ml');

-- 4. Inserção de 10 Pedidos de Impressão (com id_maquina obrigatório e data DATE)
INSERT INTO pedidos (id_cliente, id_maquina, codigo_material, data_solicitacao, nome_arquivo, tempo_estimado_minutos, peso_estimado, status_pedido) VALUES
(1, 1, 1, '2026-11-01', 'suporte_celular.stl', 120, 45.00, 'Na Fila'),
(2, 2, 3, '2026-11-01', 'engrenagem_v1.stl', 180, 70.00, 'Na Fila'),
(3, 1, 1, '2026-11-02', 'prototipo_protese.stl', 240, 110.00, 'Imprimindo'),
(4, 2, 4, '2026-11-02', 'carcaca_sensor.stl', 300, 150.00, 'Imprimindo'),
(1, 1, 2, '2026-10-28', 'chaveiro_turma.stl', 60, 15.00, 'Concluído'),
(5, 3, 5, '2026-10-29', 'miniatura_mini.stl', 150, 40.00, 'Concluído'),
(2, 2, 3, '2026-10-30', 'suporte_placa.stl', 90, 35.00, 'Falhou'),
(3, 1, 2, '2026-11-03', 'caixa_eletronica.stl', 210, 95.00, 'Na Fila'),
(4, 3, 5, '2026-10-31', 'prototipo_dental.stl', 180, 50.00, 'Cancelado'),
(5, 1, 1, '2026-11-01', 'braco_robotico.stl', 360, 220.00, 'Concluído');

-- 5. Inserção de 2 Manutenções
INSERT INTO manutencoes (id_maquina, data_manutencao, descricao_servico, custo, tipo_manutencao) VALUES
(1, '2026-10-15', 'Troca de bico extrusor 0.4mm e nivelamento da mesa.', 45.00, 'Preventiva'),
(3, '2026-10-20', 'Substituição do filme FEP do tanque de resina.', 120.00, 'Corretiva');
USE laboratorio;

-- 1. Quais são todos os pedidos que estão atualmente com o status "Na Fila"?
SELECT 
    id_pedido,
    id_cliente,
    id_maquina,
    nome_arquivo,
    data_solicitacao,
    tempo_estimado_minutos,
    status_pedido
FROM pedidos
WHERE status_pedido = 'Na Fila';

-- 2. Qual é a quantidade total em estoque do material do tipo "PLA"? (Utilizar SUM)
SELECT 
    tipo_polimero,
    SUM(quantidade_atual) AS total_estoque,
    unidade_medida
FROM materiais
WHERE tipo_polimero = 'PLA'
GROUP BY tipo_polimero, unidade_medida;

-- 3. Quais pedidos foram realizados por usuários da categoria "Aluno"? (JOIN entre clientes e pedidos)
SELECT 
    p.id_pedido,
    c.nome AS nome_cliente,
    c.categoria,
    p.nome_arquivo,
    p.data_solicitacao,
    p.status_pedido
FROM pedidos p
INNER JOIN clientes c ON p.id_cliente = c.id
WHERE c.categoria = 'Aluno';

-- 4. Relatório que mostra o nome do usuário, o nome do arquivo impresso, a marca da impressora utilizada e a cor do material gasto (Múltiplos JOINs)
SELECT 
    c.nome AS nome_cliente,
    p.nome_arquivo AS arquivo_impresso,
    m.marca AS marca_impressora,
    mat.cor_predominante AS cor_material
FROM pedidos p
INNER JOIN clientes c ON p.id_cliente = c.id
INNER JOIN maquinas m ON p.id_maquina = m.id
LEFT JOIN materiais mat ON p.codigo_material = mat.codigo_material;

-- 5. Qual é o tempo total estimado de impressão alocado para cada máquina no momento? (GROUP BY por máquina)
SELECT 
    m.id AS id_maquina,
    m.marca,
    m.modelo,
    SUM(p.tempo_estimado_minutos) AS tempo_total_minutos
FROM pedidos p
INNER JOIN maquinas m ON p.id_maquina = m.id
GROUP BY m.id, m.marca, m.modelo;
