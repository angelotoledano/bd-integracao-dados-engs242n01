-- =====================================================================
-- Parte 4 - Consultas de validação com o cliente (PostgreSQL 16)
-- Somente leitura. Pré-requisito: DDL + carga.
-- Blocos: A = conferência de fevereiro/2025 (reunião)
--         B = erros encontrados nos dados (E01...)
--         C = verificações que devem voltar vazias
-- O roteiro está em docs/parte4_validacao.md
-- =====================================================================

-- ############################ BLOCO A ################################

-- [A01] Volume carregado: total e fevereiro (bater com a planilha)
SELECT 'venda' AS tabela, COUNT(*) AS linhas_total,
       COUNT(*) FILTER (WHERE data_emissao >= DATE '2025-02-01' AND data_emissao < DATE '2025-03-01') AS linhas_fev
FROM venda
UNION ALL
SELECT 'pedido_compra', COUNT(*),
       COUNT(*) FILTER (WHERE data_pedido >= DATE '2025-02-01' AND data_pedido < DATE '2025-03-01')
FROM pedido_compra
UNION ALL
SELECT 'entradas_mercadoria', COUNT(*),
       COUNT(*) FILTER (WHERE data_entrada >= DATE '2025-02-01' AND data_entrada < DATE '2025-03-01')
FROM entradas_mercadoria
UNION ALL SELECT 'produtos_filial', COUNT(*), NULL FROM produtos_filial
UNION ALL SELECT 'fornecedor', COUNT(*), NULL FROM fornecedor
UNION ALL SELECT 'stg_pedido_compra_extra', COUNT(*), NULL FROM stg_pedido_compra_extra;

-- [A02] Vendas de fevereiro por filial, com total geral
SELECT COALESCE(filial_id::text, 'TOTAL')           AS filial,
       COUNT(*)                                     AS linhas,
       SUM(qtde_vendida)                            AS quantidade,
       ROUND(SUM(qtde_vendida * valor_unitario), 2) AS valor
FROM venda
WHERE data_emissao >= DATE '2025-02-01' AND data_emissao < DATE '2025-03-01'
GROUP BY ROLLUP (filial_id)
ORDER BY filial_id NULLS LAST;

-- [A03] Vendas dia a dia, incluindo dias sem movimento
SELECT to_char(d.dia, 'DD/MM/YYYY')                                AS dia,
       COUNT(v.venda_id)                                           AS linhas,
       COALESCE(ROUND(SUM(v.qtde_vendida * v.valor_unitario), 2), 0) AS valor
FROM generate_series(DATE '2025-02-01', DATE '2025-02-28', INTERVAL '1 day') AS d(dia)
LEFT JOIN venda v ON v.data_emissao = d.dia::date
GROUP BY d.dia
ORDER BY d.dia;

-- [A04] Vendas de fevereiro item a item (conferência com cupom/nota)
SELECT venda_id, filial_id, to_char(data_emissao, 'DD/MM/YYYY') AS data,
       produto_id, qtde_vendida, valor_unitario,
       ROUND(qtde_vendida * valor_unitario, 2) AS valor
FROM venda
WHERE data_emissao >= DATE '2025-02-01' AND data_emissao < DATE '2025-03-01'
ORDER BY data_emissao, venda_id;

-- [A05] Parte do valor de fevereiro com e sem cadastro de produto na filial
SELECT CASE WHEN p.produto_id IS NULL THEN 'Sem cadastro' ELSE 'Com cadastro' END AS situacao,
       COUNT(*) AS linhas,
       ROUND(SUM(v.qtde_vendida * v.valor_unitario), 2) AS valor
FROM venda v
LEFT JOIN produtos_filial p ON p.filial_id = v.filial_id AND p.produto_id = v.produto_id
WHERE v.data_emissao >= DATE '2025-02-01' AND v.data_emissao < DATE '2025-03-01'
GROUP BY 1
ORDER BY 1;

-- [A06] Pedidos de compra de fevereiro
SELECT COUNT(*)                                       AS pedidos,
       COUNT(*) FILTER (WHERE ordem_compra = 0)       AS sem_oc,
       SUM(qtde_pedida)                               AS qtde_pedida,
       SUM(qtde_entregue)                             AS qtde_entregue,
       SUM(qtde_pendente)                             AS qtde_pendente,
       ROUND(SUM(qtde_pedida * preco_compra), 2)      AS valor_pedido,
       ROUND(SUM(qtde_pedida * preco_compra)
             FILTER (WHERE ordem_compra = 0), 2)      AS valor_sem_oc
FROM pedido_compra
WHERE data_pedido >= DATE '2025-02-01' AND data_pedido < DATE '2025-03-01';

-- [A07] Entradas de fevereiro
SELECT COUNT(*)                                       AS entradas,
       SUM(qtde_recebida)                             AS qtde_recebida,
       ROUND(SUM(qtde_recebida * custo_unitario), 2)  AS valor_recebido
FROM entradas_mercadoria
WHERE data_entrada >= DATE '2025-02-01' AND data_entrada < DATE '2025-03-01';

-- [A08] Pedido x entrada quando um dos dois é de fevereiro
SELECT COALESCE(p.pedido_id::text, '(sem pedido)') AS pedido,
       COALESCE(p.ordem_compra, e.ordem_compra)    AS ordem_compra,
       COALESCE(p.produto_id, e.produto_id)        AS produto_id,
       to_char(p.data_pedido, 'DD/MM/YYYY')        AS data_pedido,
       to_char(e.data_entrada, 'DD/MM/YYYY')       AS data_entrada,
       e.nro_nfe, p.qtde_pedida, p.qtde_entregue, e.qtde_recebida
FROM pedido_compra p
FULL JOIN entradas_mercadoria e
       ON p.ordem_compra <> 0
      AND e.ordem_compra = p.ordem_compra
      AND e.produto_id   = p.produto_id
      AND e.filial_id    = p.filial_id
WHERE (p.data_pedido  >= DATE '2025-02-01' AND p.data_pedido  < DATE '2025-03-01')
   OR (e.data_entrada >= DATE '2025-02-01' AND e.data_entrada < DATE '2025-03-01')
ORDER BY 2, 1;

-- ############################ BLOCO B ################################
-- Erros e inconsistências (base inteira; a coluna de data mostra o mês).

-- [E01] pedido_compra: bloco solto, sem cabeçalho, nas colunas M:W
SELECT * FROM stg_pedido_compra_extra ORDER BY linha_planilha;

-- [E02] Bloco solto diverge do pedido oficial (primeiro pedido do produto)
SELECT p.pedido_id, s.linha_planilha, p.produto_id, p.data_pedido,
       p.ordem_compra AS oc_oficial,       s.ordem_compra AS oc_bloco,
       p.qtde_pedida  AS pedida_oficial,   s.qtde_pedida  AS pedida_bloco,
       p.qtde_entregue AS entregue_oficial, s.qtde_entregue AS entregue_bloco
FROM stg_pedido_compra_extra s
JOIN pedido_compra p
  ON p.pedido_id = (SELECT MIN(x.pedido_id) FROM pedido_compra x
                     WHERE x.produto_id = s.produto_id AND x.data_pedido = s.data_pedido)
WHERE (p.ordem_compra, p.qtde_pedida, p.qtde_entregue)
      IS DISTINCT FROM (s.ordem_compra, s.qtde_pedida, s.qtde_entregue)
ORDER BY p.pedido_id;

-- [E03] Código de fornecedor em formatos diferentes (F8 nas abas fornecedor e
--       produtos_filial; número puro em pedido_compra)
SELECT idfornecedor, codigo_origem, razao_social
FROM fornecedor
WHERE codigo_origem IS DISTINCT FROM idfornecedor::text
  AND codigo_origem IS NOT NULL
ORDER BY idfornecedor;

-- [E04] Vendas de produtos que não existem no cadastro (nenhuma filial)
SELECT v.venda_id, v.data_emissao, v.filial_id, v.produto_id, v.qtde_vendida, v.valor_unitario
FROM venda v
WHERE NOT EXISTS (SELECT 1 FROM produtos_filial p WHERE p.produto_id = v.produto_id)
ORDER BY v.venda_id;

-- [E05] Vendas em filiais sem nenhum produto cadastrado
SELECT v.venda_id, v.data_emissao, v.filial_id, v.produto_id, v.qtde_vendida, v.valor_unitario
FROM venda v
WHERE NOT EXISTS (SELECT 1 FROM produtos_filial p WHERE p.filial_id = v.filial_id)
ORDER BY v.venda_id;

-- [E06] Quantidade fracionada em item vendido por unidade (UN)
SELECT venda_id, data_emissao, produto_id, qtde_vendida, unidade_medida
FROM venda
WHERE unidade_medida = 'UN' AND qtde_vendida <> TRUNC(qtde_vendida)
ORDER BY venda_id;

-- [E07] Horário da venda repetido em toda a base (provável valor padrão)
SELECT horariomov, COUNT(*) AS vendas,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS percentual
FROM venda
GROUP BY horariomov
HAVING COUNT(*) > 0.9 * (SELECT COUNT(*) FROM venda);

-- [E08] Produtos diferentes com o mesmo preço unitário de venda
--       (padrão de linhas copiadas trocando apenas o código)
SELECT a.valor_unitario,
       a.venda_id AS venda_a, a.produto_id AS produto_a, a.data_emissao AS data_a,
       b.venda_id AS venda_b, b.produto_id AS produto_b, b.data_emissao AS data_b
FROM venda a
JOIN venda b ON b.valor_unitario = a.valor_unitario
            AND b.venda_id > a.venda_id
            AND b.produto_id <> a.produto_id
ORDER BY a.venda_id, b.venda_id;

-- [E09] Preço praticado diferente do preço de venda cadastrado
SELECT v.venda_id, v.data_emissao, v.produto_id, v.valor_unitario, p.preco_venda,
       ROUND(100 * (v.valor_unitario - p.preco_venda) / NULLIF(p.preco_venda, 0), 1) AS dif_pct
FROM venda v
JOIN produtos_filial p ON p.filial_id = v.filial_id AND p.produto_id = v.produto_id
WHERE v.valor_unitario <> p.preco_venda
ORDER BY v.venda_id;

-- [E10] Cadastro com preço de venda menor que o preço de compra
SELECT filial_id, produto_id, preco_compra, preco_venda, preco_venda - preco_compra AS margem
FROM produtos_filial
WHERE preco_venda < preco_compra
ORDER BY LENGTH(produto_id), produto_id;

-- [E11] Fornecedor do cadastro diferente do fornecedor dos pedidos
SELECT p.filial_id, p.produto_id, p.idfornecedor AS fornecedor_cadastro,
       c.fornecedor_id AS fornecedor_pedido, COUNT(*) AS pedidos
FROM produtos_filial p
JOIN pedido_compra c ON c.filial_id = p.filial_id AND c.produto_id = p.produto_id
WHERE c.fornecedor_id IS DISTINCT FROM p.idfornecedor
GROUP BY p.filial_id, p.produto_id, p.idfornecedor, c.fornecedor_id
ORDER BY LENGTH(p.produto_id), p.produto_id;

-- [E12] Data de entrega anterior à data do pedido
SELECT pedido_id, produto_id, data_pedido, data_entrega, data_entrega - data_pedido AS dias
FROM pedido_compra
WHERE data_entrega < data_pedido
ORDER BY pedido_id;

-- [E13] Pedidos sem ordem de compra (não podem ser ligados a nenhuma entrada),
--       apesar de terem data de entrega preenchida
SELECT pedido_id, data_pedido, produto_id, ordem_compra, qtde_pedida, qtde_entregue, data_entrega
FROM pedido_compra
WHERE ordem_compra = 0
ORDER BY pedido_id;

-- [E14] Possíveis pedidos em duplicidade (mesmo produto, datas, preço e fornecedor)
SELECT produto_id, data_pedido, data_entrega, preco_compra, fornecedor_id,
       COUNT(*) AS pedidos,
       string_agg(pedido_id || ' (qtde ' || qtde_pedida::float8 || ', OC ' || ordem_compra || ')',
                  '; ' ORDER BY pedido_id) AS detalhe
FROM pedido_compra
GROUP BY filial_id, produto_id, data_pedido, data_entrega, preco_compra, fornecedor_id
HAVING COUNT(*) > 1
ORDER BY LENGTH(produto_id), produto_id;

-- [E15] Preço de compra do pedido diferente do cadastro
SELECT c.pedido_id, c.data_pedido, c.produto_id, c.preco_compra AS preco_pedido,
       p.preco_compra AS preco_cadastro
FROM pedido_compra c
JOIN produtos_filial p ON p.filial_id = c.filial_id AND p.produto_id = c.produto_id
WHERE c.preco_compra <> p.preco_compra
ORDER BY c.pedido_id;

-- [E16] Entradas cuja ordem de compra não existe nos pedidos
SELECT e.nro_nfe, e.data_entrada, e.ordem_compra, e.produto_id, e.qtde_recebida
FROM entradas_mercadoria e
WHERE NOT EXISTS (SELECT 1 FROM pedido_compra p
                   WHERE p.ordem_compra = e.ordem_compra AND e.ordem_compra <> 0)
ORDER BY e.ordem_compra;

-- [E17] Quantidade entregue no pedido diferente da soma das entradas (com OC)
SELECT p.pedido_id, p.ordem_compra, p.produto_id, p.data_pedido,
       MIN(e.data_entrada) AS data_entrada, p.qtde_entregue,
       COALESCE(SUM(e.qtde_recebida), 0)                   AS qtde_nas_entradas,
       COALESCE(SUM(e.qtde_recebida), 0) - p.qtde_entregue AS diferenca
FROM pedido_compra p
LEFT JOIN entradas_mercadoria e
       ON e.ordem_compra = p.ordem_compra AND e.produto_id = p.produto_id
      AND e.filial_id = p.filial_id
WHERE p.ordem_compra <> 0
GROUP BY p.pedido_id, p.ordem_compra, p.produto_id, p.item, p.data_pedido, p.qtde_entregue
HAVING COALESCE(SUM(e.qtde_recebida), 0) <> p.qtde_entregue
ORDER BY p.pedido_id;

-- [E18] Recebido a mais que o pedido
SELECT p.pedido_id, p.ordem_compra, p.produto_id, p.data_pedido,
       MIN(e.data_entrada) AS data_entrada, p.qtde_pedida,
       SUM(e.qtde_recebida)                 AS qtde_recebida,
       SUM(e.qtde_recebida) - p.qtde_pedida AS excedente
FROM pedido_compra p
JOIN entradas_mercadoria e
  ON e.ordem_compra = p.ordem_compra AND e.produto_id = p.produto_id
 AND e.filial_id = p.filial_id
WHERE p.ordem_compra <> 0
GROUP BY p.pedido_id, p.ordem_compra, p.produto_id, p.item, p.data_pedido, p.qtde_pedida
HAVING SUM(e.qtde_recebida) > p.qtde_pedida
ORDER BY p.pedido_id;

-- [E19] Mercadoria recebida antes da data do pedido
SELECT p.pedido_id, p.ordem_compra, p.produto_id, p.data_pedido, e.data_entrada, e.nro_nfe,
       e.data_entrada - p.data_pedido AS dias
FROM pedido_compra p
JOIN entradas_mercadoria e
  ON e.ordem_compra = p.ordem_compra AND e.produto_id = p.produto_id
 AND e.filial_id = p.filial_id
WHERE p.ordem_compra <> 0 AND e.data_entrada < p.data_pedido
ORDER BY p.pedido_id;

-- [E20] Data de entrada da nota diferente da data de entrega do pedido
SELECT p.pedido_id, p.ordem_compra, p.produto_id, p.data_pedido, p.data_entrega, e.data_entrada, e.nro_nfe
FROM pedido_compra p
JOIN entradas_mercadoria e
  ON e.ordem_compra = p.ordem_compra AND e.produto_id = p.produto_id
 AND e.filial_id = p.filial_id
WHERE p.ordem_compra <> 0 AND e.data_entrada IS DISTINCT FROM p.data_entrega
ORDER BY p.pedido_id;

-- [E21] Custo da nota diferente do preço negociado no pedido
SELECT p.pedido_id, p.ordem_compra, p.produto_id, p.data_pedido, e.data_entrada, p.preco_compra, e.custo_unitario,
       ROUND((100 * (e.custo_unitario - p.preco_compra) / NULLIF(p.preco_compra, 0))::numeric, 1) AS dif_pct
FROM pedido_compra p
JOIN entradas_mercadoria e
  ON e.ordem_compra = p.ordem_compra AND e.produto_id = p.produto_id
 AND e.filial_id = p.filial_id
WHERE p.ordem_compra <> 0 AND e.custo_unitario <> p.preco_compra
ORDER BY p.pedido_id;

-- ############################ BLOCO C ################################
-- Cada linha deve mostrar 0 ocorrências.

-- [C01] Verificações de integridade
SELECT 'qtde ou valor nulo, zero ou negativo em venda' AS verificacao, COUNT(*) AS ocorrencias
FROM venda WHERE qtde_vendida IS NULL OR qtde_vendida <= 0 OR valor_unitario <= 0
UNION ALL
SELECT 'venda_id repetido', COUNT(*)
FROM (SELECT venda_id FROM venda GROUP BY venda_id, item HAVING COUNT(*) > 1) x
UNION ALL
SELECT 'pedido_id repetido', COUNT(*)
FROM (SELECT pedido_id FROM pedido_compra GROUP BY pedido_id, item HAVING COUNT(*) > 1) x
UNION ALL
SELECT 'NF-e repetida', COUNT(*)
FROM (SELECT nro_nfe FROM entradas_mercadoria GROUP BY nro_nfe, item HAVING COUNT(*) > 1) x
UNION ALL
SELECT 'entregue maior que pedido (dentro do pedido)', COUNT(*)
FROM pedido_compra WHERE qtde_entregue > qtde_pedida
UNION ALL
SELECT 'qtde_pendente incoerente', COUNT(*)
FROM pedido_compra WHERE qtde_pendente <> qtde_pedida - qtde_entregue
UNION ALL
SELECT 'OC com produto diferente entre pedido e entrada', COUNT(*)
FROM pedido_compra p JOIN entradas_mercadoria e ON e.ordem_compra = p.ordem_compra
WHERE p.ordem_compra <> 0 AND e.produto_id <> p.produto_id
UNION ALL
SELECT 'descrição divergente entre tabelas', COUNT(*)
FROM (SELECT produto_id
        FROM (SELECT produto_id, descricao FROM produtos_filial
              UNION SELECT produto_id, descricao_produto FROM pedido_compra
              UNION SELECT produto_id, descricao_produto FROM entradas_mercadoria) d
       GROUP BY produto_id HAVING COUNT(*) > 1) x
UNION ALL
SELECT 'pedido ou entrada de produto sem cadastro', COUNT(*)
FROM (SELECT filial_id, produto_id FROM pedido_compra
      UNION SELECT filial_id, produto_id FROM entradas_mercadoria) m
WHERE NOT EXISTS (SELECT 1 FROM produtos_filial p
                   WHERE p.filial_id = m.filial_id AND p.produto_id = m.produto_id)
UNION ALL
SELECT 'estoque ou preço de cadastro zero ou negativo', COUNT(*)
FROM produtos_filial WHERE estoque < 0 OR preco_compra <= 0 OR preco_venda <= 0;
