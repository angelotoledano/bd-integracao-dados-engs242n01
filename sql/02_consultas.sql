-- =====================================================================
-- Parte 2 - Consultas básicas (PostgreSQL 16)
-- Pré-requisito: 01_ddl_postgres.sql + carga dos dados.
-- No MySQL: 2.1 roda sem mudanças (esperado, não testado); em 2.2 trocar
-- string_agg(x, ', ' ORDER BY y) por GROUP_CONCAT(x ORDER BY y SEPARATOR ', ')
-- e usar CONCAT() no lugar de ||.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 2.1 Total vendido (quantidade e R$) por produto em fevereiro/2025
--     Soma todas as filiais. LEFT JOIN para não perder produtos vendidos
--     que não estão no cadastro (em fevereiro, P22 a P27).
--     O valor é qtde * valor_unitario, arredondado só depois de somar.
-- ---------------------------------------------------------------------
WITH cadastro AS (
    SELECT produto_id, MAX(descricao) AS descricao
    FROM produtos_filial
    GROUP BY produto_id
)
SELECT v.produto_id,
       c.descricao,
       SUM(v.qtde_vendida)                              AS qtde_vendida,
       ROUND(SUM(v.qtde_vendida * v.valor_unitario), 2) AS valor_total,
       CASE WHEN c.produto_id IS NULL THEN 'SEM CADASTRO' ELSE '' END AS alerta
FROM venda v
LEFT JOIN cadastro c ON c.produto_id = v.produto_id
WHERE v.data_emissao >= DATE '2025-02-01'
  AND v.data_emissao <  DATE '2025-03-01'
GROUP BY v.produto_id, c.produto_id, c.descricao
ORDER BY LENGTH(v.produto_id), v.produto_id;

-- 2.1b Total geral do mês (para bater com a soma das linhas acima)
SELECT COUNT(*)                                     AS linhas_de_venda,
       COUNT(DISTINCT produto_id)                   AS produtos,
       SUM(qtde_vendida)                            AS qtde_vendida,
       ROUND(SUM(qtde_vendida * valor_unitario), 2) AS valor_total
FROM venda
WHERE data_emissao >= DATE '2025-02-01'
  AND data_emissao <  DATE '2025-03-01';

-- ---------------------------------------------------------------------
-- 2.2 Produtos requisitados e NÃO recebidos
--     Regra do cliente: a entrada se liga ao pedido por ORDEM_COMPRA.
--     Também se exige o mesmo produto e a mesma filial. ordem_compra = 0
--     significa "sem OC" e nunca se liga a uma entrada.
--     Considera todo o período da base.
--     A última coluna é um alerta: o mesmo produto tem entrada sob outra OC.
--     Pela regra ela NÃO conta como recebimento, mas precisa ser conferida.
-- ---------------------------------------------------------------------
SELECT p.pedido_id,
       p.data_pedido,
       p.produto_id,
       p.descricao_produto,
       p.ordem_compra,
       p.qtde_pedida,
       p.qtde_entregue AS qtde_entregue_no_pedido,
       CASE WHEN p.ordem_compra = 0 THEN 'Sem ordem de compra'
            ELSE 'OC sem entrada' END AS motivo,
       (SELECT string_agg(e.nro_nfe || ' (OC ' || e.ordem_compra || ')', ', '
                          ORDER BY e.nro_nfe)
          FROM entradas_mercadoria e
         WHERE e.produto_id = p.produto_id
           AND e.filial_id  = p.filial_id) AS entradas_do_mesmo_produto
FROM pedido_compra p
WHERE NOT EXISTS (
        SELECT 1
          FROM entradas_mercadoria e
         WHERE p.ordem_compra <> 0
           AND e.ordem_compra  = p.ordem_compra
           AND e.produto_id    = p.produto_id
           AND e.filial_id     = p.filial_id
           AND e.qtde_recebida > 0)
ORDER BY p.pedido_id;

-- 2.2b Visão por produto: requisitado e sem NENHUMA entrada, sob qualquer OC.
--      Com os dados atuais retorna 0 linhas.
SELECT DISTINCT p.produto_id, p.descricao_produto
FROM pedido_compra p
WHERE NOT EXISTS (SELECT 1
                    FROM entradas_mercadoria e
                   WHERE e.produto_id = p.produto_id
                     AND e.filial_id  = p.filial_id
                     AND e.qtde_recebida > 0);

-- 2.2c Complemento: situação do recebimento dos pedidos COM ordem de compra.
--      saldo positivo = falta receber; negativo = recebido a mais.
--      As entradas são somadas antes do JOIN para não duplicar linhas.
WITH recebido AS (
    SELECT ordem_compra, produto_id, filial_id, SUM(qtde_recebida) AS qtde
    FROM entradas_mercadoria
    WHERE ordem_compra <> 0
    GROUP BY ordem_compra, produto_id, filial_id
)
SELECT p.pedido_id, p.ordem_compra, p.produto_id,
       p.qtde_pedida,
       p.qtde_entregue                       AS entregue_segundo_pedido,
       COALESCE(r.qtde, 0)                   AS recebido_segundo_entradas,
       p.qtde_pedida - COALESCE(r.qtde, 0)   AS saldo,
       CASE WHEN COALESCE(r.qtde, 0) = 0             THEN 'Não recebido'
            WHEN COALESCE(r.qtde, 0) < p.qtde_pedida THEN 'Parcial'
            WHEN COALESCE(r.qtde, 0) = p.qtde_pedida THEN 'Total'
            ELSE 'Excedente' END             AS situacao
FROM pedido_compra p
LEFT JOIN recebido r
       ON r.ordem_compra = p.ordem_compra
      AND r.produto_id   = p.produto_id
      AND r.filial_id    = p.filial_id
WHERE p.ordem_compra <> 0
ORDER BY p.pedido_id;
