# Parte 1 - Implantação e importação

## 1. Resumo

| Tabela | Planilha | Script original* | Carga corrigida |
|---|---:|---:|---:|
| fornecedor | 20 | 0 | 20 |
| produtos_filial | 20 | 0 | 20 |
| pedido_compra | 29 (+9 em bloco solto) | 0 | 29 (+9 em quarentena) |
| entradas_mercadoria | 20 | 20, todas sem data | 20 |
| venda | 33 | 0 | 33 |

\* Script original sobre o DDL corrigido. Os outros cenários estão na seção 5. Em todos, o script termina com "Importação concluída com sucesso!".

## 2. Ferramentas e ambiente de teste

| Item | Usado |
|---|---|
| Banco | PostgreSQL 16.15 |
| Execução de SQL | `psql` |
| Importação | `scripts/importar.py` (Python 3.13, openpyxl 3.1.5) |
| Perfil da planilha | openpyxl; pandas 3.0.5 para reproduzir o script original |

**Limitações do teste:**

- O `psycopg2` não estava instalado. O script original e o modo de carga direta do novo script rodaram com um substituto mínimo, feito só para o teste, sobre a biblioteca `libpq` do PostgreSQL. **Falta repetir com o `psycopg2` real.**
- O arquivo `sql/05_carga_dados.sql` foi executado com o `psql`, sem substituto. Os dois caminhos geraram dados idênticos.
- **Nada foi executado em MySQL.** O `01_ddl_mysql.sql` e a carga no MySQL precisam de teste.
- O DBeaver não foi usado.

## 3. Como reproduzir (banco vazio)

```bash
createdb lojas
psql -v ON_ERROR_STOP=1 -d lojas -f sql/01_ddl_postgres.sql

# opção A: arquivo SQL (não precisa de driver Python)
psql -v ON_ERROR_STOP=1 -d lojas -f sql/05_carga_dados.sql

# opção B: carga direta
pip install openpyxl psycopg2-binary
PGHOST=localhost PGDATABASE=lojas PGUSER=postgres PGPASSWORD=... python scripts/importar.py

psql -d lojas -f sql/02_consultas.sql
psql -v ON_ERROR_STOP=1 -d lojas -f sql/03_transformacoes.sql
psql -d lojas -f sql/04_validacao.sql
```

Use uma das opções, não as duas. Para gerar o SQL de novo: `python scripts/importar.py --gerar-sql sql/05_carga_dados.sql`.

**DBeaver ou MySQL:** criar o banco, executar o DDL correspondente e depois o `05_carga_dados.sql` como script (no DBeaver, *Executar script SQL*). O arquivo usa apenas `INSERT` padrão. No DBeaver, ative a opção de parar no primeiro erro. O assistente de importação de dados também serve, mas exige tratar manualmente os códigos `F8`, a coluna `idproduto` e o bloco solto.

## 4. Erros no DDL

### 4.1 Mensagens do `01_ddl_enunciado.sql` no PostgreSQL

Foram criadas só `venda` e `pedido_compra`. Cada comando para no primeiro erro, então os erros escondidos foram revelados corrigindo um de cada vez.

| # | Tabela | Mensagem | Causa | Correção |
|---|---|---|---|---|
| 1 | entradas_mercadoria | `column "ordem_compra" named in key does not exist` | Coluna não declarada, embora seja o vínculo com o pedido | Coluna criada |
| 2 | produtos_filial | `syntax error at or near "("` | Falta vírgula antes de `CONSTRAINT` | Vírgula incluída |
| 3 | produtos_filial (escondido) | `column "idproduto" named in key does not exist` | A coluna se chama `produto_id` | PK `(filial_id, produto_id)` |
| 4 | fornecedor | `column "idproduto" named in key does not exist` | Produto não pertence à chave do fornecedor | PK `(idfornecedor)` |

O mesmo comando da tabela `fornecedor` também tinha o nome `idforncedor` errado, que não gera mensagem.

### 4.2 Erros que não impedem a criação, mas quebram a carga ou o modelo

| Problema | Efeito | Correção |
|---|---|---|
| `decricao` | O script insere em `descricao`: nenhuma linha de produto entra | `descricao` |
| `idfonecedor` | Nome não bate com o script | `idfornecedor` |
| `idforncedor` | Nome não bate com o script: nenhum fornecedor entra | `idfornecedor` |
| Fornecedor `varchar(25)` em uma tabela e `int4` em outras | Impede a chave estrangeira; `F8` não cabe em `int4` | `integer` em todas, código original em `codigo_origem` |
| `fornecedor_id DEFAULT 0` | Aponta para fornecedor inexistente | Sem padrão, com FK |
| `filial_id int4 NULL` dentro da PK | O PostgreSQL força `NOT NULL` sem avisar | `NOT NULL` explícito |
| Nenhuma chave estrangeira | Aceita registros órfãos | FKs de fornecedor |

### 4.3 Decisões de projeto (melhorias)

- Identificadores `float8` viraram `bigint`/`integer`: ponto flutuante não é seguro para chave.
- Quantidades viraram `numeric(15,3)` e preços `numeric(12,4)`.
- Removidos os padrões `''` e `'0'` de `produto_id` (e `0` de `pedido_id`), que escondiam dado ausente.
- `produto_id` com `varchar(25)` em todas as tabelas.
- Tabela `stg_pedido_compra_extra` para o bloco solto, e índices para os vínculos e para o filtro por data.
- O nome `pk_consumo` da venda foi mantido para não afetar quem dependa dele.
- Sem FK de venda para produto nem de entrada para pedido: a origem tem órfãos, que seriam rejeitados.

### 4.4 MySQL (análise do código, sem execução)

- `public.venda` seria lido como tabela do banco `public`.
- `'00:00:00'::character varying` é erro de sintaxe.
- Os erros de colunas inexistentes na PK e da vírgula também se aplicam.
- Coluna declarada `NULL` dentro de PK é rejeitada pelo MySQL.
- `int4`, `int8` e `float8` **não** são erro: são sinônimos aceitos ([documentação](https://dev.mysql.com/doc/refman/8.4/en/other-vendor-data-types.html)).

## 5. Script original (`scripts/importar_original.py`)

### 5.1 Linhas no banco (`SELECT COUNT(*)`) em três cenários

| Tabela | Planilha | A: DDL como veio | B: DDL só com sintaxe corrigida | C: DDL corrigido | O script anuncia (A / B / C) |
|---|---:|---:|---:|---:|---|
| fornecedor | 20 | tabela não existe | 0 | 0 | 20 / 20 / 20 |
| produtos_filial | 20 | tabela não existe | 0 | 0 | 20 / 20 / 20 |
| pedido_compra | 29 | 29, sem datas | 29, sem datas | 0 | 29 / 29 / 0 |
| entradas_mercadoria | 20 | tabela não existe | 20, sem datas | 20, sem datas | 20 / 20 / 20 |
| venda | 33 | 0 | 0 | 0 | 33 / 33 / 33 |

O cenário B corrige apenas os quatro erros da seção 4.1.

| Falha | Cenários | Motivo |
|---|---|---|
| `venda`: `null value in column "data_emissao" ... violates not-null constraint` | A, B, C | Defeito de data (item 1 abaixo) |
| `fornecedor` e `produtos_filial`: coluna `idfornecedor`/`descricao` não existe | B | Nomes errados no DDL |
| `fornecedor` e `produtos_filial`: `invalid input syntax for type integer: "F1"` | C | O script não converte o código |
| `pedido_compra`: violação da FK de fornecedor | C | Consequência de `fornecedor` vazio |

### 5.2 Defeitos do script

| # | Linhas | Defeito | Consequência |
|---|---|---|---|
| 1 | 16-22 | `excel_para_data` espera número serial, mas as células chegam como data. `int(Timestamp)` gera `TypeError`, engolido por `except:` | **Todas as datas viram NULL** |
| 2 | 48-51, 81-84, 128-131, 162-165, 196-199 | `rollback()` a cada erro, com um único `commit` no fim da tabela | Um erro apaga as linhas já inseridas naquela tabela |
| 3 | 54, 87, 168, 202 | Imprime `len(df)` como "registros inseridos" | Informa sucesso com 0 linhas |
| 4 | 134 | Conta tentativas sem erro, mesmo as desfeitas ou ignoradas | Contagem pode ser falsa |
| 5 | 208 | "Concluída com sucesso" sem qualquer condição, código de saída 0 | Falha passa despercebida |
| 6 | 96-99 | `iloc[:, :12]` descarta colunas sem avisar e renomeia por posição | Bloco M:W some; mudança de ordem trocaria colunas |
| 7 | 43, 70, 110, 150, 184 | `ON CONFLICT DO NOTHING` | Duplicatas ignoradas em silêncio |
| 8 | 75-78, 117, 121-124, 157, 160, 188, 191-193 | Ausentes viram 0, filial 1 ou 00:00:00 | Inventa dado |
| 9 | 45-46, 73-74, 115, 153, 155, 189 | `str()` em célula vazia grava o texto `nan` | Lixo no banco |
| 10 | 45, 79 | Código `F8` enviado sem conversão | Incompatível com coluna inteira |
| 11 | 72-193 | `float()` em dinheiro e chaves, `int()` truncando decimais | Perda de precisão sem aviso |
| 12 | 6-13 | Caminho relativo à pasta atual e senha no código | Frágil e inseguro |
| 13 | 9 | Comentário cita porta 3006 no MySQL (o padrão é 3306), e o script só funciona em PostgreSQL | Engana quem configura |

**Teste do defeito 2:** no cenário B, criei de propósito uma restrição que rejeita só o pedido 15. Entraram 14 linhas (pedidos 16 a 29), os pedidos 1 a 14 foram desfeitos e o script informou 28.

O teste também confirma o defeito 4. Os defeitos 7, 8, 9 e 11 foram identificados na leitura do código; com a planilha atual, nem todos chegam a se manifestar.

## 6. Estrutura da planilha

"Tipo na célula" é o que está gravado no arquivo.

### venda (33 linhas, colunas A:I)

| Coluna | Tipo na célula | Tipo no banco |
|---|---|---|
| venda_id | inteiro | bigint |
| data_emissao | data | date |
| horariomov | texto | varchar(8) |
| produto_id | texto | varchar(25) |
| qtde_vendida | número, com decimais | numeric(15,3) |
| valor_unitario | número | numeric(12,4) |
| filial_id | inteiro | integer |
| item | inteiro | integer |
| unidade_medida | texto | varchar(3) |

### pedido_compra (29 linhas, A:L; bloco solto de 9 linhas em M:W)

| Coluna | Tipo na célula | Tipo no banco |
|---|---|---|
| pedido_id | inteiro | bigint |
| data_pedido, data_entrega | data | date |
| item | inteiro | integer |
| produto_id, descricao_produto | texto | varchar(25), varchar(255) |
| ordem_compra | inteiro | bigint |
| qtde_pedida, qtde_entregue | inteiro | numeric(15,3) |
| filial_id, fornecedor_id | inteiro | integer |
| preco_compra | número | numeric(12,4) |
| *(não existe)* qtde_pendente | calculada: pedida - entregue | numeric(15,3) |

O bloco M:W não tem cabeçalho. A ordem foi deduzida do conteúdo: data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, qtde_pendente (confere com pedida - entregue nas 9 linhas) e preco_compra.

### entradas_mercadoria (20 linhas, A:I)

| Coluna | Tipo na célula | Tipo no banco |
|---|---|---|
| data_entrada | data | date |
| nro_nfe | texto | varchar(255) |
| item | inteiro | integer |
| produto_id, descricao_produto | texto | varchar(25), varchar(255) |
| ordem_compra | inteiro | bigint |
| qtde_recebida | inteiro | numeric(15,3) |
| filial_id | inteiro | integer |
| custo_unitario | número | numeric(12,4) |

### produtos_filial (20 linhas, A:H)

| Coluna | Tipo na célula | Tipo no banco |
|---|---|---|
| filial_id | inteiro | integer |
| **idproduto** | texto | `produto_id` varchar(25) |
| descricao | texto | varchar(255) |
| estoque | inteiro | numeric(15,3) |
| preco_unitario, preco_compra, preco_venda | número | numeric(12,4) |
| idfornecedor | texto (`F8`) | integer |

### fornecedor (20 linhas, A:B)

| Coluna | Tipo na célula | Tipo no banco |
|---|---|---|
| idfornecedor | texto (`F1`) | integer + `codigo_origem` |
| razao_social | texto | varchar(255) |

## 7. Tratamentos da carga corrigida

**Conversões**
- Datas: a célula de data é usada diretamente; número serial do Excel também é aceito; qualquer outra coisa interrompe a carga.
- Quantidades e preços em decimal exato, rejeitando mais casas do que a coluna comporta.
- Inteiros rejeitam valores com fração.

**Normalizações**
- Espaços nas pontas removidos; texto vazio vira `NULL`.
- `idproduto` passa a `produto_id`.
- `F8` passa a 8, com o original preservado. **Premissa a confirmar:** o número depois do `F` é o mesmo `fornecedor_id` dos pedidos.
- `qtde_pendente` calculada.

**Validações antes de gravar**
- Abas e cabeçalhos exatamente como esperado; dado em coluna desconhecida interrompe a carga.
- Campos obrigatórios, chaves duplicadas e fornecedores inexistentes.

**Segurança da carga**
- Uma única transação: grava tudo ou nada.
- A carga direta exige tabelas vazias e, antes do `COMMIT`, confere contagens e somas. O arquivo SQL usa transação e chaves primárias, mas não faz essa conferência: execute com `ON_ERROR_STOP` e confira as contagens.
- Conexão por variáveis de ambiente, sem senha no código.

**Não corrigido de propósito:** nenhum valor de negócio foi alterado. Datas incoerentes, órfãos e divergências foram carregados como estão e listados em [parte4_validacao.md](parte4_validacao.md).

## 8. Resultado final

| Conferência | Valor (planilha = banco) |
|---|---:|
| Soma de qtde_vendida | 421,72 |
| Soma de qtde_vendida x valor_unitario | 34.768,2152 |
| Soma de qtde_pedida | 1.071 |
| Soma de qtde_entregue | 434 |
| Soma de qtde_recebida | 1.014 |
| Soma do estoque | 1.881 |

Contagens na tabela da seção 1.

```sql
SELECT 'fornecedor' AS tabela, COUNT(*) FROM fornecedor
UNION ALL SELECT 'produtos_filial', COUNT(*) FROM produtos_filial
UNION ALL SELECT 'pedido_compra', COUNT(*) FROM pedido_compra
UNION ALL SELECT 'entradas_mercadoria', COUNT(*) FROM entradas_mercadoria
UNION ALL SELECT 'venda', COUNT(*) FROM venda
UNION ALL SELECT 'stg_pedido_compra_extra', COUNT(*) FROM stg_pedido_compra_extra;
```
