-- =====================================================================
-- Parte 3 - Transformações de dados (PostgreSQL 16)
-- Pode ser executado mais de uma vez.
-- Não é compatível com MySQL (to_char, plpgsql e sequence): lá os
-- equivalentes são CONCAT_WS, DATE_FORMAT(d, '%d/%m/%Y') e um trigger próprio.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 3.1 "produto_id - descricao" (só o código quando não há descrição)
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_produto_formatado(p_id text, p_descricao text)
RETURNS text
LANGUAGE sql IMMUTABLE
AS $$ SELECT concat_ws(' - ', p_id, NULLIF(btrim(p_descricao), '')) $$;

-- ---------------------------------------------------------------------
-- 3.1 + 3.2 Visões com produto concatenado e datas em DD/MM/YYYY.
-- As datas viram TEXTO: filtrar e ordenar sempre pelas tabelas originais.
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_pedido_compra_formatado AS
SELECT pedido_id,
       item,
       fn_produto_formatado(produto_id, descricao_produto) AS produto,
       ordem_compra,
       to_char(data_pedido,  'DD/MM/YYYY') AS data_pedido,
       to_char(data_entrega, 'DD/MM/YYYY') AS data_entrega,
       qtde_pedida,
       qtde_entregue,
       qtde_pendente,
       preco_compra,
       filial_id,
       fornecedor_id
FROM pedido_compra;

-- venda não tem descrição: ela vem do cadastro da mesma filial, quando existe.
CREATE OR REPLACE VIEW vw_venda_formatada AS
SELECT v.venda_id,
       v.item,
       fn_produto_formatado(v.produto_id, p.descricao) AS produto,
       to_char(v.data_emissao, 'DD/MM/YYYY') AS data_emissao,
       v.horariomov,
       v.qtde_vendida,
       v.valor_unitario,
       v.unidade_medida,
       v.filial_id
FROM venda v
LEFT JOIN produtos_filial p
       ON p.filial_id = v.filial_id AND p.produto_id = v.produto_id;

-- produtos_filial não tem campos de data.
CREATE OR REPLACE VIEW vw_produtos_formatado AS
SELECT filial_id,
       fn_produto_formatado(produto_id, descricao) AS produto,
       estoque,
       preco_unitario,
       preco_compra,
       preco_venda,
       idfornecedor
FROM produtos_filial;

SELECT * FROM vw_pedido_compra_formatado ORDER BY pedido_id;
SELECT * FROM vw_venda_formatada ORDER BY venda_id;
SELECT * FROM vw_produtos_formatado ORDER BY filial_id, LENGTH(produto), produto;

-- ---------------------------------------------------------------------
-- 3.3 Produtos requisitados "mais de 10 vezes" no período
--
-- INTERPRETAÇÃO ADOTADA: QUANTIDADE requisitada maior que 10 (> 10),
-- somada por produto e data da solicitação, no período 01/01 a 31/03/2025.
-- Motivos:
--   * o exemplo do enunciado mostra "Qtde Requisitada = 15" ao lado de uma
--     única data de solicitação;
--   * lida ao pé da letra ("mais de 10 pedidos do mesmo produto"), a consulta
--     volta vazia: nenhum produto tem mais de 2 pedidos (ver 3.3b).
-- Efeito nos dados atuais: P12 a P20 têm dois pedidos na mesma data, que são
-- somados (possíveis duplicidades, ver parte4_validacao.md). Assim, os 20
-- grupos passam do limite. CONFIRMAR A REGRA COM O CLIENTE.
-- ---------------------------------------------------------------------
SELECT fn_produto_formatado(produto_id, MAX(descricao_produto)) AS "Produto",
       SUM(qtde_pedida)                                         AS "Qtde Requisitada",
       to_char(data_pedido, 'DD/MM/YYYY')                       AS "Data Solicitação"
FROM pedido_compra
WHERE data_pedido >= DATE '2025-01-01'
  AND data_pedido <  DATE '2025-04-01'
GROUP BY produto_id, data_pedido
HAVING SUM(qtde_pedida) > 10
ORDER BY data_pedido, LENGTH(produto_id), produto_id;

-- 3.3b Leitura literal: mais de 10 PEDIDOS do produto no período (0 linhas).
SELECT fn_produto_formatado(produto_id, MAX(descricao_produto)) AS "Produto",
       COUNT(*) AS "Qtde de Pedidos"
FROM pedido_compra
WHERE data_pedido >= DATE '2025-01-01'
  AND data_pedido <  DATE '2025-04-01'
GROUP BY produto_id
HAVING COUNT(*) > 10;

-- 3.3c Alternativa linha a linha (sem somar): cada requisição com mais de
--      10 unidades. Exclui as requisições pequenas (pedidos 22 a 29).
SELECT fn_produto_formatado(produto_id, descricao_produto) AS "Produto",
       qtde_pedida                        AS "Qtde Requisitada",
       to_char(data_pedido, 'DD/MM/YYYY') AS "Data Solicitação"
FROM pedido_compra
WHERE data_pedido >= DATE '2025-01-01'
  AND data_pedido <  DATE '2025-04-01'
  AND qtde_pedida > 10
ORDER BY data_pedido, pedido_id;

-- ---------------------------------------------------------------------
-- 3.4 Trigger: novo idfornecedor numérico em produtos_filial
--
-- Ao inserir um produto SEM fornecedor, o trigger:
--   1) gera o próximo número;
--   2) cria o registro correspondente em fornecedor, marcado como
--      "CADASTRO PENDENTE" (mantém a chave estrangeira válida);
--   3) grava o número no produto.
-- Se o idfornecedor for informado, é respeitado, e a FK rejeita um código
-- inexistente (evita criar fornecedor por erro de digitação).
-- ---------------------------------------------------------------------
CREATE SEQUENCE IF NOT EXISTS seq_idfornecedor AS integer;

-- Posiciona a sequência depois do maior código já carregado.
SELECT setval('seq_idfornecedor', COALESCE(MAX(idfornecedor), 0) + 1, false)
FROM fornecedor;

CREATE OR REPLACE FUNCTION fn_gera_idfornecedor()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    v_id integer;
BEGIN
    IF NEW.idfornecedor IS NOT NULL THEN
        RETURN NEW;
    END IF;

    -- Produto já cadastrado (ex.: INSERT ... ON CONFLICT): não cria
    -- um fornecedor que ficaria sem uso.
    SELECT idfornecedor INTO v_id
      FROM produtos_filial
     WHERE filial_id = NEW.filial_id AND produto_id = NEW.produto_id;
    IF FOUND THEN
        NEW.idfornecedor := v_id;
        RETURN NEW;
    END IF;

    -- Pula números já usados por cadastros feitos manualmente.
    LOOP
        v_id := nextval('seq_idfornecedor');
        INSERT INTO fornecedor (idfornecedor, razao_social)
        VALUES (v_id, 'CADASTRO PENDENTE - fornecedor ' || v_id)
        ON CONFLICT (idfornecedor) DO NOTHING;
        EXIT WHEN FOUND;
    END LOOP;

    NEW.idfornecedor := v_id;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_produtos_filial_idfornecedor ON produtos_filial;
CREATE TRIGGER trg_produtos_filial_idfornecedor
BEFORE INSERT ON produtos_filial
FOR EACH ROW
EXECUTE FUNCTION fn_gera_idfornecedor();

-- Teste manual (não deixa dados; apenas a sequência avança):
-- BEGIN;
-- INSERT INTO produtos_filial (filial_id, produto_id, descricao)
-- VALUES (1, 'TESTE', 'Produto de teste');
-- SELECT p.produto_id, p.idfornecedor, f.razao_social
--   FROM produtos_filial p JOIN fornecedor f USING (idfornecedor)
--  WHERE p.produto_id = 'TESTE';
-- ROLLBACK;
