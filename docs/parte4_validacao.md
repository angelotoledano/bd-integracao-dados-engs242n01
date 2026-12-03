# Parte 4 - Validação dos dados de fevereiro/2025 com o cliente

## Conclusão antes da reunião

**Os dados de fevereiro foram carregados fielmente, mas ainda não devem ser aprovados.** A carga confere com a planilha; o problema está no conteúdo da origem. Recebimentos não batem com pedidos, há vendas de produtos sem cadastro e datas impossíveis. A proposta é aprovar a *carga*, registrar cada pendência com responsável e prazo, e dar o aceite dos *dados* após a correção na origem.

Período: 01/02/2025 a 28/02/2025, pela data de emissão (vendas), do pedido (compras) e de entrada (recebimentos).

## 1. Números para confirmar (planilha = banco)

| Indicador de fevereiro | Valor | Consulta |
|---|---:|---|
| Linhas de venda | 14 | A01, A02 |
| Quantidade vendida | 173,22 | A02 |
| Valor vendido | R$ 14.093,17 | A02 |
| ... filial 1 | R$ 13.545,64 | A02 |
| ... filial 2 | R$ 547,53 | A02 |
| ... de produtos sem cadastro na filial (6 linhas) | R$ 3.241,24 | A05 |
| Dias com venda | 6 de 28 (07, 17, 18, 20, 22 e 28) | A03 |
| Pedidos de compra | 17 (9 sem OC) | A06 |
| Quantidade pedida / entregue / pendente, segundo os pedidos | 619 / 299 / 320 | A06 |
| Valor pedido | R$ 28.396,93 (R$ 3.228,07 sem OC) | A06 |
| Entradas de mercadoria | 10 notas | A07 |
| Quantidade e valor recebidos | 468 / R$ 36.722,92 | A07 |

Pedidos e entradas do mês não se comparam diretamente: uma nota de fevereiro pode ser de um pedido de janeiro. Use a A08, item a item.

## 2. Pontos a validar

1. **Completude.** Só há venda em 6 dias do mês. A loja não vendeu nos outros 22, ou a extração está incompleta? É a primeira pergunta.
2. **Totais de vendas** por filial, dia e produto, contra o relatório do sistema atual e o fechamento de caixa.
3. **Cadastro:** produtos P22 a P27 e filiais 2 e 3.
4. **Compras:** quais pedidos valem (sem OC, possíveis duplicidades, bloco solto).
5. **Recebimento:** quantidade, data e custo de cada nota contra o pedido da mesma OC.
6. **Preços:** significado de `preco_unitario`, `preco_compra`, `preco_venda`; margem negativa.
7. **Regras de negócio:** o que é "requisitado e não recebido"; se "mais de 10 vezes" é quantidade ou número de pedidos; se `F8` equivale a `8`; se um produto pode ter vários fornecedores.
8. **Estoque:** qual a data de referência. Sem saldo inicial e sem todos os movimentos, a base não permite conferir o estoque.

## 3. Técnicas para garantir exatidão e precisão

| Técnica | Como aplicar | Situação |
|---|---|---|
| Contagem de linhas | Planilha x banco, por tabela | Feita, confere |
| Totais de controle | Somas de quantidade, valor e estoque na carga | Feita, confere |
| Carga tudo ou nada | Uma transação, sem valores padrão e sem ignorar conflitos | Implementada |
| Integridade de chaves | PKs e FK de fornecedor no banco; órfãos por consulta | Feita (E04, E05, E16) |
| Regras de domínio e cronologia | Quantidade por unidade, margem, ordem das datas | Feita (E06, E10, E12, E19) |
| Conciliação entre tabelas | Pedido x entrada por OC; venda x cadastro | Feita (E09, E15, E17, E18, E21) |
| Conciliação com fonte externa | Relatórios do ERP, XML das NF-e, fechamento de caixa | **Depende do cliente** |
| Amostragem dirigida | Rastrear do documento ao banco: pedido 9 (quantidade recebida bate com a pedida), pedido 3 (excedente), pedido 19 (versões conflitantes), venda 14 (maior valor do mês) | Na reunião |
| Precisão numérica | `numeric` para dinheiro e quantidade; arredondar só no total | Implementada |
| Revalidação | Corrigir na origem, recarregar em banco vazio e rodar de novo o `04_validacao.sql` | Após a reunião |

## 4. Roteiro da reunião (cerca de 90 minutos)

Participantes: responsável por compras, recebimento, cadastro, financeiro e quem extrai os dados. Pedir antes: relatório de vendas de fevereiro, XML ou DANFE das notas e a lista de pedidos do sistema atual.

| Tempo | Etapa | O que dizer ao cliente | Consultas |
|---|---|---|---|
| 10 min | Abertura | "Vamos confirmar que o banco mostra o que a sua operação fez em fevereiro. Nada foi alterado nos seus dados; só formatos e tipos." | - |
| 10 min | Carga | "A quantidade de linhas e os totais são os mesmos da planilha." | A01 |
| 20 min | Vendas | "Este é o seu faturamento por filial e por dia. Confere com o caixa?" | A02 a A05, E04 a E09 |
| 25 min | Compras e recebimento | "Para cada ordem de compra, o que foi pedido e o que chegou." | A06 a A08, E12 a E21 |
| 10 min | Cadastro e origem | "Estas decisões precisam vir de vocês antes de corrigirmos." | E01 a E03, E10, E11 |
| 10 min | Demonstração de uso | Consultas das Partes 2 e 3 e o cadastro automático de fornecedor | `02`, `03` |
| 5 min | Encerramento | Ler as decisões, com responsável e prazo, e marcar a revalidação | Ata |

**Critérios de aceite:** totais de vendas e compras iguais aos relatórios do cliente; nenhum item crítico sem decisão; amostra conferida contra os documentos; bloco C sem ocorrências; ata assinada.

**Registro de pendências (preencher na reunião):**

| ID | Decisão | Responsável | Prazo | Revalidado |
|---|---|---|---|---|
| | | | | |

## 5. Consultas prontas

Arquivo `sql/04_validacao.sql` (somente leitura):

| ID | Finalidade |
|---|---|
| A01 | Volume por tabela, total e fevereiro |
| A02 | Vendas por filial e total |
| A03 | Vendas por dia, com dias zerados |
| A04 | Vendas item a item |
| A05 | Valor com e sem cadastro |
| A06 | Resumo dos pedidos |
| A07 | Resumo das entradas |
| A08 | Pedido x entrada por OC |
| E01 a E21 | Um por erro (seção 6) |
| C01 | Verificações sem ocorrência |

Também levar a 2.1 (vendas por produto) e a 2.2 (não recebidos) de `sql/02_consultas.sql`.

## 6. Todos os erros encontrados nos dados

"Linhas" é o resultado sobre a base inteira. "Fev" é quanto desse resultado tem alguma data em fevereiro; "indireto" indica dado de cadastro. "Confirmar" e "suspeita" são divergências que podem ter explicação legítima.

| ID | Erro | Gravidade | Linhas | Fev |
|---|---|---|---|---|
| E01 | Bloco solto sem cabeçalho nas colunas M:W de `pedido_compra` | Crítico | 9 linhas | 7 com data em fev |
| E02 | O bloco contradiz os pedidos oficiais 19 e 20 | Crítico | 2 pedidos | 2 |
| E03 | Código de fornecedor em dois formatos (`F8` e `8`) | Alto | 20 fornecedores | indireto |
| E04 | Vendas de produtos sem cadastro (P21 a P28) | Crítico | 13 vendas | 6 |
| E05 | Vendas em filiais sem cadastro de produtos (2 e 3) | Alto | 4 vendas | 1 |
| E06 | Quantidade fracionada em unidade `UN` | Alto | 5 vendas | 2 |
| E07 | Todas as vendas às 08:00:00 | Médio (suspeita) | 33 de 33 | todas as 14 |
| E08 | Produtos diferentes com preço idêntico, em padrão de cópia | Alto (suspeita) | 13 pares | 12 pares com data em fev |
| E09 | Preço vendido diferente do preço de venda cadastrado | Confirmar | 20 de 20 vendas com cadastro | 8 |
| E10 | Preço de venda menor que o de compra | Alto | 4 produtos (P1, P8, P15, P18) | indireto |
| E11 | Fornecedor do cadastro diferente do fornecedor do pedido | Confirmar | 16 produtos | indireto |
| E12 | Entrega anterior ao pedido | Crítico | 20 pedidos | 17 |
| E13 | Pedidos sem ordem de compra (OC 0) | Crítico | 11 pedidos (19 a 29) | 9 |
| E14 | Possíveis pedidos em duplicidade | Alto | 9 grupos | 7 |
| E15 | Preço de compra do pedido diferente do cadastro | Confirmar | 29 de 29 | 17 |
| E16 | Entradas com OC inexistente nos pedidos | Crítico | 2 notas (NFE19, NFE20) | 1 |
| E17 | `qtde_entregue` do pedido diferente da soma das entradas | Crítico | 18 de 18 pedidos com OC | 14 |
| E18 | Recebido acima do pedido | Crítico | 7 pedidos | 5 |
| E19 | Entrada anterior à data do pedido | Alto | 9 entradas | 7 |
| E20 | Data da entrada diferente da data de entrega | Médio | 17 de 18 | 15 |
| E21 | Custo da nota diferente do preço do pedido | Alto | 18 de 18 | 14 |

### Origem e estrutura

#### E01 - Bloco solto sem cabeçalho nas colunas M:W de `pedido_compra`

Linhas 22 a 30 da planilha têm um segundo pedido ao lado. O script original descartava o bloco sem avisar.

**Perguntar:** O bloco é rascunho, versão antiga ou dado que deveria estar na tabela?

```sql
SELECT * FROM stg_pedido_compra_extra ORDER BY linha_planilha;
```

#### E02 - O bloco contradiz os pedidos oficiais 19 e 20

7 linhas do bloco repetem os pedidos 12 a 18 em OC e quantidades. Nos pedidos 19 e 20, o oficial tem OC 0 (quantidades 20 e 25); o bloco tem OC 19 e 20 (quantidades 40 e 86; no 20, entregue 78).

**Perguntar:** Qual versão é a verdadeira?

```sql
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
```

#### E03 - Código de fornecedor em dois formatos (`F8` e `8`)

Sem padronizar, as abas não se relacionam. Na carga, `F8` virou 8 e o original ficou em `codigo_origem`.

**Perguntar:** `F8` e `8` são o mesmo fornecedor?

```sql
SELECT idfornecedor, codigo_origem, razao_social
FROM fornecedor
WHERE codigo_origem IS DISTINCT FROM idfornecedor::text
  AND codigo_origem IS NOT NULL
ORDER BY idfornecedor;
```

### Vendas

#### E04 - Vendas de produtos sem cadastro (P21 a P28)

Não há descrição, preço, estoque nem fornecedor para esses códigos.

**Perguntar:** São produtos novos não cadastrados ou códigos errados?

```sql
SELECT v.venda_id, v.data_emissao, v.filial_id, v.produto_id, v.qtde_vendida, v.valor_unitario
FROM venda v
WHERE NOT EXISTS (SELECT 1 FROM produtos_filial p WHERE p.produto_id = v.produto_id)
ORDER BY v.venda_id;
```

#### E05 - Vendas em filiais sem cadastro de produtos (2 e 3)

Só a filial 1 existe no cadastro de produtos.

**Perguntar:** As filiais 2 e 3 existem? Onde está o cadastro delas?

```sql
SELECT v.venda_id, v.data_emissao, v.filial_id, v.produto_id, v.qtde_vendida, v.valor_unitario
FROM venda v
WHERE NOT EXISTS (SELECT 1 FROM produtos_filial p WHERE p.filial_id = v.filial_id)
ORDER BY v.venda_id;
```

#### E06 - Quantidade fracionada em unidade `UN`

Ex.: 38,6 e 37,11 unidades.

**Perguntar:** A unidade está errada (KG, L) ou a quantidade?

```sql
SELECT venda_id, data_emissao, produto_id, qtde_vendida, unidade_medida
FROM venda
WHERE unidade_medida = 'UN' AND qtde_vendida <> TRUNC(qtde_vendida)
ORDER BY venda_id;
```

#### E07 - Todas as vendas às 08:00:00

Indica horário padrão ou perdido na extração.

**Perguntar:** O sistema de origem grava o horário real?

```sql
SELECT horariomov, COUNT(*) AS vendas,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS percentual
FROM venda
GROUP BY horariomov
HAVING COUNT(*) > 0.9 * (SELECT COUNT(*) FROM venda);
```

#### E08 - Produtos diferentes com preço idêntico, em padrão de cópia

As vendas 21 a 28 repetem o preço das vendas 13 a 20 com outro código; 29 a 33 repetem 24 a 28 em março.

**Perguntar:** São vendas reais? Conferir com cupons ou XML.

```sql
SELECT a.valor_unitario,
       a.venda_id AS venda_a, a.produto_id AS produto_a, a.data_emissao AS data_a,
       b.venda_id AS venda_b, b.produto_id AS produto_b, b.data_emissao AS data_b
FROM venda a
JOIN venda b ON b.valor_unitario = a.valor_unitario
            AND b.venda_id > a.venda_id
            AND b.produto_id <> a.produto_id
ORDER BY a.venda_id, b.venda_id;
```

#### E09 - Preço vendido diferente do preço de venda cadastrado

Variação de -94,8% a +323,5%.

**Perguntar:** Há promoção ou tabela por data? Qual preço está certo?

```sql
SELECT v.venda_id, v.data_emissao, v.produto_id, v.valor_unitario, p.preco_venda,
       ROUND(100 * (v.valor_unitario - p.preco_venda) / NULLIF(p.preco_venda, 0), 1) AS dif_pct
FROM venda v
JOIN produtos_filial p ON p.filial_id = v.filial_id AND p.produto_id = v.produto_id
WHERE v.valor_unitario <> p.preco_venda
ORDER BY v.venda_id;
```

### Cadastro de produtos

#### E10 - Preço de venda menor que o de compra

Margem negativa no cadastro.

**Perguntar:** Preços trocados, digitação ou venda com prejuízo intencional?

```sql
SELECT filial_id, produto_id, preco_compra, preco_venda, preco_venda - preco_compra AS margem
FROM produtos_filial
WHERE preco_venda < preco_compra
ORDER BY LENGTH(produto_id), produto_id;
```

#### E11 - Fornecedor do cadastro diferente do fornecedor do pedido

Ex.: P1 tem fornecedor 8 no cadastro e 1 no pedido.

**Perguntar:** Um produto pode ter vários fornecedores? Se não, qual vale?

```sql
SELECT p.filial_id, p.produto_id, p.idfornecedor AS fornecedor_cadastro,
       c.fornecedor_id AS fornecedor_pedido, COUNT(*) AS pedidos
FROM produtos_filial p
JOIN pedido_compra c ON c.filial_id = p.filial_id AND c.produto_id = p.produto_id
WHERE c.fornecedor_id IS DISTINCT FROM p.idfornecedor
GROUP BY p.filial_id, p.produto_id, p.idfornecedor, c.fornecedor_id
ORDER BY LENGTH(p.produto_id), p.produto_id;
```

### Pedidos de compra

#### E12 - Entrega anterior ao pedido

Até 48 dias antes.

**Perguntar:** As datas estão trocadas? `data_entrega` é prevista ou realizada?

```sql
SELECT pedido_id, produto_id, data_pedido, data_entrega, data_entrega - data_pedido AS dias
FROM pedido_compra
WHERE data_entrega < data_pedido
ORDER BY pedido_id;
```

#### E13 - Pedidos sem ordem de compra (OC 0)

Não se ligam a nenhuma entrada, mas têm `data_entrega` preenchida.

**Perguntar:** São requisições ainda sem OC ou a OC se perdeu?

```sql
SELECT pedido_id, data_pedido, produto_id, ordem_compra, qtde_pedida, qtde_entregue, data_entrega
FROM pedido_compra
WHERE ordem_compra = 0
ORDER BY pedido_id;
```

#### E14 - Possíveis pedidos em duplicidade

P12 a P20 têm dois pedidos com mesmas datas, preço e fornecedor; mudam quantidade e OC.

**Perguntar:** São compras complementares ou duplicidade?

```sql
SELECT produto_id, data_pedido, data_entrega, preco_compra, fornecedor_id,
       COUNT(*) AS pedidos,
       string_agg(pedido_id || ' (qtde ' || qtde_pedida::float8 || ', OC ' || ordem_compra || ')',
                  '; ' ORDER BY pedido_id) AS detalhe
FROM pedido_compra
GROUP BY filial_id, produto_id, data_pedido, data_entrega, preco_compra, fornecedor_id
HAVING COUNT(*) > 1
ORDER BY LENGTH(produto_id), produto_id;
```

#### E15 - Preço de compra do pedido diferente do cadastro

Nenhum pedido usa o preço cadastrado.

**Perguntar:** O cadastro guarda o último custo, o médio ou o de tabela?

```sql
SELECT c.pedido_id, c.data_pedido, c.produto_id, c.preco_compra AS preco_pedido,
       p.preco_compra AS preco_cadastro
FROM pedido_compra c
JOIN produtos_filial p ON p.filial_id = c.filial_id AND p.produto_id = c.produto_id
WHERE c.preco_compra <> p.preco_compra
ORDER BY c.pedido_id;
```

### Entradas de mercadoria (vínculo por OC)

#### E16 - Entradas com OC inexistente nos pedidos

OC 19 e 20 só aparecem no bloco solto (E01).

**Perguntar:** Confirmar a OC correta dos pedidos 19 e 20.

```sql
SELECT e.nro_nfe, e.data_entrada, e.ordem_compra, e.produto_id, e.qtde_recebida
FROM entradas_mercadoria e
WHERE NOT EXISTS (SELECT 1 FROM pedido_compra p
                   WHERE p.ordem_compra = e.ordem_compra AND e.ordem_compra <> 0)
ORDER BY e.ordem_compra;
```

#### E17 - `qtde_entregue` do pedido diferente da soma das entradas

Nenhum pedido bate com as notas.

**Perguntar:** Qual é a fonte oficial do recebimento?

```sql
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
```

#### E18 - Recebido acima do pedido

Ex.: OC 3 pediu 12 e recebeu 88.

**Perguntar:** Houve aceite do excedente? A nota está correta?

```sql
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
```

#### E19 - Entrada anterior à data do pedido

Até 57 dias antes.

**Perguntar:** A compra foi lançada depois do recebimento?

```sql
SELECT p.pedido_id, p.ordem_compra, p.produto_id, p.data_pedido, e.data_entrada, e.nro_nfe,
       e.data_entrada - p.data_pedido AS dias
FROM pedido_compra p
JOIN entradas_mercadoria e
  ON e.ordem_compra = p.ordem_compra AND e.produto_id = p.produto_id
 AND e.filial_id = p.filial_id
WHERE p.ordem_compra <> 0 AND e.data_entrada < p.data_pedido
ORDER BY p.pedido_id;
```

#### E20 - Data da entrada diferente da data de entrega

Só o pedido 1 coincide.

**Perguntar:** Qual data representa o recebimento físico?

```sql
SELECT p.pedido_id, p.ordem_compra, p.produto_id, p.data_pedido, p.data_entrega, e.data_entrada, e.nro_nfe
FROM pedido_compra p
JOIN entradas_mercadoria e
  ON e.ordem_compra = p.ordem_compra AND e.produto_id = p.produto_id
 AND e.filial_id = p.filial_id
WHERE p.ordem_compra <> 0 AND e.data_entrada IS DISTINCT FROM p.data_entrega
ORDER BY p.pedido_id;
```

#### E21 - Custo da nota diferente do preço do pedido

Variação de -86,2% a +520%.

**Perguntar:** O preço negociado é conferido no recebimento?

```sql
SELECT p.pedido_id, p.ordem_compra, p.produto_id, p.data_pedido, e.data_entrada, p.preco_compra, e.custo_unitario,
       ROUND((100 * (e.custo_unitario - p.preco_compra) / NULLIF(p.preco_compra, 0))::numeric, 1) AS dif_pct
FROM pedido_compra p
JOIN entradas_mercadoria e
  ON e.ordem_compra = p.ordem_compra AND e.produto_id = p.produto_id
 AND e.filial_id = p.filial_id
WHERE p.ordem_compra <> 0 AND e.custo_unitario <> p.preco_compra
ORDER BY p.pedido_id;
```

## 7. Verificações sem ocorrência

Todas retornam 0 com os dados atuais.

```sql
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
```

## 8. Pontos de atenção (não classificados como erro)

- A base vai de janeiro a março; filtrar o período em todo relatório.
- Descrições e razões sociais são genéricas ("Produto 1", "Fornecedor 1 LTDA"). Confirmar se é base de teste ou anonimizada.
- Números de nota (`NFE1`...) não são chaves de acesso de NF-e. Pedir a chave de 44 dígitos e o fornecedor, para identificar cada nota sem ambiguidade.
- Todas as linhas têm `item = 1`.
- A aba `venda` tem colunas vazias além da I, sem efeito na carga.
- O cabeçalho do código do produto é `idproduto` no cadastro e `produto_id` nas outras abas; a carga renomeia.
- Em pedidos e entradas só aparece a filial 1.

## 9. Depois do aceite

Criar chaves estrangeiras de venda para produto e de entrada para pedido; restrições para margem, datas e quantidade por unidade (como aviso ou bloqueio, conforme a decisão do cliente); trocar OC 0 por `NULL`; e rodar o `04_validacao.sql` a cada carga.
