-- =====================================================================
-- DDL corrigido - MySQL 8.x
-- ATENÇÃO: não executado em um servidor MySQL (indisponível no ambiente de
-- desenvolvimento). Testar antes de usar.
--   CREATE DATABASE lojas CHARACTER SET utf8mb4;
--   mysql --default-character-set=utf8mb4 lojas < sql/01_ddl_mysql.sql
-- Marcações: [ERRO] impedia a execução ou a carga | [MELHORIA] decisão de projeto
-- Diferenças em relação ao enunciado, específicas do MySQL:
--   * [ERRO] "public." é interpretado como nome de banco: removido.
--   * [ERRO] '...'::character varying é sintaxe exclusiva do PostgreSQL: removido.
--   * int4, int8 e float8 são sinônimos aceitos, trocados pelos nomes nativos.
-- No MySQL, CREATE TABLE faz commit implícito: não há transação no DDL.
-- =====================================================================


-- Criada primeiro, pois é referenciada por produtos_filial e pedido_compra.
CREATE TABLE fornecedor (
    idfornecedor   int          NOT NULL,   -- [ERRO] nome era idforncedor; tipo varchar(25) conflitava com int4 das outras tabelas
    razao_social   varchar(255) NOT NULL,
    codigo_origem  varchar(25)  NULL,       -- [MELHORIA] preserva o código da planilha ('F8' -> idfornecedor 8)
    CONSTRAINT fornecedor_pkey PRIMARY KEY (idfornecedor),  -- [ERRO] a PK citava idproduto, que não existe
    CONSTRAINT fornecedor_codigo_origem_uk UNIQUE (codigo_origem)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE produtos_filial (
    filial_id      int           NOT NULL,           -- [ERRO] declarado NULL, mas faz parte da PK
    produto_id     varchar(25)   NOT NULL,           -- [MELHORIA] era varchar(255); igualado às demais tabelas
    descricao      varchar(255)  NOT NULL,           -- [ERRO] nome era decricao
    estoque        decimal(15,3) NOT NULL DEFAULT 0,
    preco_unitario decimal(12,4) NOT NULL DEFAULT 0, -- [MELHORIA] dinheiro em decimal, não em float8
    preco_compra   decimal(12,4) NOT NULL DEFAULT 0,
    preco_venda    decimal(12,4) NOT NULL DEFAULT 0,
    idfornecedor   int           NULL,               -- [ERRO] nome era idfonecedor
    -- [ERRO] faltava a vírgula antes do CONSTRAINT e a PK citava idproduto
    CONSTRAINT produtos_filial_pkey PRIMARY KEY (filial_id, produto_id),
    CONSTRAINT produtos_filial_fornecedor_fk FOREIGN KEY (idfornecedor)
        REFERENCES fornecedor (idfornecedor)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE pedido_compra (
    pedido_id         bigint        NOT NULL,           -- [MELHORIA] identificadores eram float8
    data_pedido       date          NULL,
    item              int           NOT NULL DEFAULT 0,
    produto_id        varchar(25)   NOT NULL,           -- [MELHORIA] removido DEFAULT '0' (mascarava ausência)
    descricao_produto varchar(255)  NULL,
    ordem_compra      bigint        NOT NULL DEFAULT 0, -- 0 = sem ordem de compra (convenção da origem)
    qtde_pedida       decimal(15,3) NULL,
    filial_id         int           NULL,
    data_entrega      date          NULL,
    qtde_entregue     decimal(15,3) NOT NULL DEFAULT 0,
    qtde_pendente     decimal(15,3) NOT NULL DEFAULT 0,
    preco_compra      decimal(12,4) NULL DEFAULT 0,
    fornecedor_id     int           NULL,               -- [ERRO] DEFAULT 0 apontaria para fornecedor inexistente
    CONSTRAINT pedido_compra_pkey PRIMARY KEY (pedido_id, produto_id, item),
    CONSTRAINT pedido_compra_fornecedor_fk FOREIGN KEY (fornecedor_id)
        REFERENCES fornecedor (idfornecedor)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE entradas_mercadoria (
    data_entrada      date          NULL,
    nro_nfe           varchar(255)  NOT NULL,
    item              int           NOT NULL DEFAULT 0,
    produto_id        varchar(25)   NOT NULL,
    descricao_produto varchar(255)  NULL,
    ordem_compra      bigint        NOT NULL DEFAULT 0, -- [ERRO] coluna ausente, embora usada na PK e no vínculo com o pedido
    qtde_recebida     decimal(15,3) NULL,
    filial_id         int           NULL,
    custo_unitario    decimal(12,4) NOT NULL DEFAULT 0,
    CONSTRAINT entradas_mercadoria_pkey PRIMARY KEY (ordem_compra, item, produto_id, nro_nfe)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE venda (
    venda_id       bigint        NOT NULL,
    data_emissao   date          NOT NULL,
    horariomov     varchar(8)    NOT NULL DEFAULT '00:00:00',
    produto_id     varchar(25)   NOT NULL,             -- [MELHORIA] removido DEFAULT ''
    qtde_vendida   decimal(15,3) NULL,
    valor_unitario decimal(12,4) NOT NULL DEFAULT 0,
    filial_id      int           NOT NULL DEFAULT 1,
    item           int           NOT NULL DEFAULT 0,
    unidade_medida varchar(3)    NULL,
    CONSTRAINT pk_consumo PRIMARY KEY (filial_id, venda_id, data_emissao, produto_id, item, horariomov)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Quarentena: bloco solto nas colunas M:W da aba pedido_compra (sem cabeçalho).
-- Não é dado oficial; fica guardado para ser conferido com o cliente.
CREATE TABLE stg_pedido_compra_extra (
    linha_planilha    int           NOT NULL,
    data_pedido       date,
    item              int,
    produto_id        varchar(25),
    descricao_produto varchar(255),
    ordem_compra      bigint,
    qtde_pedida       decimal(15,3),
    filial_id         int,
    data_entrega      date,
    qtde_entregue     decimal(15,3),
    qtde_pendente     decimal(15,3),
    preco_compra      decimal(12,4),
    CONSTRAINT stg_pedido_compra_extra_pkey PRIMARY KEY (linha_planilha)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX ix_pedido_compra_oc   ON pedido_compra (ordem_compra, produto_id);
CREATE INDEX ix_entradas_oc        ON entradas_mercadoria (ordem_compra, produto_id);
CREATE INDEX ix_venda_data_produto ON venda (data_emissao, produto_id);

-- Não há FK de venda -> produtos_filial nem de entradas -> pedido_compra porque
-- a própria origem tem registros órfãos (ver docs/parte4_validacao.md).
-- Criá-las depois que o cliente corrigir os dados.
