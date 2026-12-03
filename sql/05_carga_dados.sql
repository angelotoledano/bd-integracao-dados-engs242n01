-- Gerado por scripts/importar.py. Executar após o DDL, em tabelas vazias.
-- PostgreSQL: psql -v ON_ERROR_STOP=1 -d <banco> -f sql/05_carga_dados.sql
BEGIN;

-- fornecedor: 20 linhas
INSERT INTO fornecedor (idfornecedor, razao_social, codigo_origem) VALUES (1, 'Fornecedor 1 LTDA', 'F1');
INSERT INTO fornecedor (idfornecedor, razao_social, codigo_origem) VALUES (2, 'Fornecedor 2 LTDA', 'F2');
INSERT INTO fornecedor (idfornecedor, razao_social, codigo_origem) VALUES (3, 'Fornecedor 3 LTDA', 'F3');
INSERT INTO fornecedor (idfornecedor, razao_social, codigo_origem) VALUES (4, 'Fornecedor 4 LTDA', 'F4');
INSERT INTO fornecedor (idfornecedor, razao_social, codigo_origem) VALUES (5, 'Fornecedor 5 LTDA', 'F5');
INSERT INTO fornecedor (idfornecedor, razao_social, codigo_origem) VALUES (6, 'Fornecedor 6 LTDA', 'F6');
INSERT INTO fornecedor (idfornecedor, razao_social, codigo_origem) VALUES (7, 'Fornecedor 7 LTDA', 'F7');
INSERT INTO fornecedor (idfornecedor, razao_social, codigo_origem) VALUES (8, 'Fornecedor 8 LTDA', 'F8');
INSERT INTO fornecedor (idfornecedor, razao_social, codigo_origem) VALUES (9, 'Fornecedor 9 LTDA', 'F9');
INSERT INTO fornecedor (idfornecedor, razao_social, codigo_origem) VALUES (10, 'Fornecedor 10 LTDA', 'F10');
INSERT INTO fornecedor (idfornecedor, razao_social, codigo_origem) VALUES (11, 'Fornecedor 11 LTDA', 'F11');
INSERT INTO fornecedor (idfornecedor, razao_social, codigo_origem) VALUES (12, 'Fornecedor 12 LTDA', 'F12');
INSERT INTO fornecedor (idfornecedor, razao_social, codigo_origem) VALUES (13, 'Fornecedor 13 LTDA', 'F13');
INSERT INTO fornecedor (idfornecedor, razao_social, codigo_origem) VALUES (14, 'Fornecedor 14 LTDA', 'F14');
INSERT INTO fornecedor (idfornecedor, razao_social, codigo_origem) VALUES (15, 'Fornecedor 15 LTDA', 'F15');
INSERT INTO fornecedor (idfornecedor, razao_social, codigo_origem) VALUES (16, 'Fornecedor 16 LTDA', 'F16');
INSERT INTO fornecedor (idfornecedor, razao_social, codigo_origem) VALUES (17, 'Fornecedor 17 LTDA', 'F17');
INSERT INTO fornecedor (idfornecedor, razao_social, codigo_origem) VALUES (18, 'Fornecedor 18 LTDA', 'F18');
INSERT INTO fornecedor (idfornecedor, razao_social, codigo_origem) VALUES (19, 'Fornecedor 19 LTDA', 'F19');
INSERT INTO fornecedor (idfornecedor, razao_social, codigo_origem) VALUES (20, 'Fornecedor 20 LTDA', 'F20');

-- produtos_filial: 20 linhas
INSERT INTO produtos_filial (filial_id, produto_id, descricao, estoque, preco_unitario, preco_compra, preco_venda, idfornecedor) VALUES (1, 'P1', 'Produto 1', 88, 42.65, 144.13, 40.79, 8);
INSERT INTO produtos_filial (filial_id, produto_id, descricao, estoque, preco_unitario, preco_compra, preco_venda, idfornecedor) VALUES (1, 'P2', 'Produto 2', 28, 79.52, 103.56, 174.18, 9);
INSERT INTO produtos_filial (filial_id, produto_id, descricao, estoque, preco_unitario, preco_compra, preco_venda, idfornecedor) VALUES (1, 'P3', 'Produto 3', 40, 119.5, 24.14, 60.69, 10);
INSERT INTO produtos_filial (filial_id, produto_id, descricao, estoque, preco_unitario, preco_compra, preco_venda, idfornecedor) VALUES (1, 'P4', 'Produto 4', 73, 89.67, 7.75, 226.5, 11);
INSERT INTO produtos_filial (filial_id, produto_id, descricao, estoque, preco_unitario, preco_compra, preco_venda, idfornecedor) VALUES (1, 'P5', 'Produto 5', 97, 135.99, 36.18, 89.92, 12);
INSERT INTO produtos_filial (filial_id, produto_id, descricao, estoque, preco_unitario, preco_compra, preco_venda, idfornecedor) VALUES (1, 'P6', 'Produto 6', 38, 161.31, 55.37, 95.6, 13);
INSERT INTO produtos_filial (filial_id, produto_id, descricao, estoque, preco_unitario, preco_compra, preco_venda, idfornecedor) VALUES (1, 'P7', 'Produto 7', 131, 153.82, 14.04, 46.64, 7);
INSERT INTO produtos_filial (filial_id, produto_id, descricao, estoque, preco_unitario, preco_compra, preco_venda, idfornecedor) VALUES (1, 'P8', 'Produto 8', 71, 140.57, 149.5, 95.28, 17);
INSERT INTO produtos_filial (filial_id, produto_id, descricao, estoque, preco_unitario, preco_compra, preco_venda, idfornecedor) VALUES (1, 'P9', 'Produto 9', 2, 30.88, 137, 164.32, 18);
INSERT INTO produtos_filial (filial_id, produto_id, descricao, estoque, preco_unitario, preco_compra, preco_venda, idfornecedor) VALUES (1, 'P10', 'Produto 10', 38, 115.71, 27.77, 87.7, 19);
INSERT INTO produtos_filial (filial_id, produto_id, descricao, estoque, preco_unitario, preco_compra, preco_venda, idfornecedor) VALUES (1, 'P11', 'Produto 11', 154, 147.99, 29.39, 44.95, 1);
INSERT INTO produtos_filial (filial_id, produto_id, descricao, estoque, preco_unitario, preco_compra, preco_venda, idfornecedor) VALUES (1, 'P12', 'Produto 12', 78, 32.47, 64.63, 276.58, 2);
INSERT INTO produtos_filial (filial_id, produto_id, descricao, estoque, preco_unitario, preco_compra, preco_venda, idfornecedor) VALUES (1, 'P13', 'Produto 13', 79, 194.04, 58.3, 99.05, 3);
INSERT INTO produtos_filial (filial_id, produto_id, descricao, estoque, preco_unitario, preco_compra, preco_venda, idfornecedor) VALUES (1, 'P14', 'Produto 14', 9, 199.56, 56.8, 80.74, 4);
INSERT INTO produtos_filial (filial_id, produto_id, descricao, estoque, preco_unitario, preco_compra, preco_venda, idfornecedor) VALUES (1, 'P15', 'Produto 15', 131, 101.15, 107.6, 29.24, 5);
INSERT INTO produtos_filial (filial_id, produto_id, descricao, estoque, preco_unitario, preco_compra, preco_venda, idfornecedor) VALUES (1, 'P16', 'Produto 16', 177, 24.64, 75.94, 278.88, 6);
INSERT INTO produtos_filial (filial_id, produto_id, descricao, estoque, preco_unitario, preco_compra, preco_venda, idfornecedor) VALUES (1, 'P17', 'Produto 17', 105, 195.63, 126.25, 183.92, 7);
INSERT INTO produtos_filial (filial_id, produto_id, descricao, estoque, preco_unitario, preco_compra, preco_venda, idfornecedor) VALUES (1, 'P18', 'Produto 18', 198, 162.2, 134.12, 105.61, 18);
INSERT INTO produtos_filial (filial_id, produto_id, descricao, estoque, preco_unitario, preco_compra, preco_venda, idfornecedor) VALUES (1, 'P19', 'Produto 19', 148, 184.36, 121.69, 234.58, 19);
INSERT INTO produtos_filial (filial_id, produto_id, descricao, estoque, preco_unitario, preco_compra, preco_venda, idfornecedor) VALUES (1, 'P20', 'Produto 20', 196, 52.04, 124.87, 157.93, 20);

-- pedido_compra: 29 linhas
INSERT INTO pedido_compra (pedido_id, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, preco_compra, fornecedor_id, qtde_pendente) VALUES (1, '2025-01-02', 1, 'P1', 'Produto 1', 1, 96, 1, '2025-02-27', 10, 46.67, 1, 86);
INSERT INTO pedido_compra (pedido_id, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, preco_compra, fornecedor_id, qtde_pendente) VALUES (2, '2025-01-07', 1, 'P2', 'Produto 2', 2, 14, 1, '2025-01-07', 7, 77.32, 2, 7);
INSERT INTO pedido_compra (pedido_id, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, preco_compra, fornecedor_id, qtde_pendente) VALUES (3, '2025-01-05', 1, 'P3', 'Produto 3', 3, 12, 1, '2025-01-03', 2, 47.82, 3, 10);
INSERT INTO pedido_compra (pedido_id, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, preco_compra, fornecedor_id, qtde_pendente) VALUES (4, '2025-01-22', 1, 'P4', 'Produto 4', 4, 27, 1, '2025-01-28', 3, 49.57, 4, 24);
INSERT INTO pedido_compra (pedido_id, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, preco_compra, fornecedor_id, qtde_pendente) VALUES (5, '2025-01-28', 1, 'P5', 'Produto 5', 5, 35, 1, '2025-02-28', 12, 57.18, 5, 23);
INSERT INTO pedido_compra (pedido_id, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, preco_compra, fornecedor_id, qtde_pendente) VALUES (6, '2025-02-22', 1, 'P6', 'Produto 6', 6, 98, 1, '2025-01-05', 55, 59.96, 6, 43);
INSERT INTO pedido_compra (pedido_id, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, preco_compra, fornecedor_id, qtde_pendente) VALUES (7, '2025-03-01', 1, 'P7', 'Produto 7', 7, 34, 1, '2025-02-01', 29, 49.22, 7, 5);
INSERT INTO pedido_compra (pedido_id, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, preco_compra, fornecedor_id, qtde_pendente) VALUES (8, '2025-02-02', 1, 'P8', 'Produto 8', 8, 29, 1, '2025-02-14', 24, 35.88, 8, 5);
INSERT INTO pedido_compra (pedido_id, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, preco_compra, fornecedor_id, qtde_pendente) VALUES (9, '2025-01-15', 1, 'P9', 'Produto 9', 9, 57, 1, '2025-01-28', 34, 28.48, 9, 23);
INSERT INTO pedido_compra (pedido_id, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, preco_compra, fornecedor_id, qtde_pendente) VALUES (10, '2025-01-09', 1, 'P10', 'Produto 10', 10, 49, 1, '2025-02-09', 4, 42.86, 10, 45);
INSERT INTO pedido_compra (pedido_id, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, preco_compra, fornecedor_id, qtde_pendente) VALUES (11, '2025-02-22', 1, 'P11', 'Produto 11', 11, 24, 1, '2025-01-08', 12, 14.82, 11, 12);
INSERT INTO pedido_compra (pedido_id, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, preco_compra, fornecedor_id, qtde_pendente) VALUES (12, '2025-02-25', 1, 'P12', 'Produto 12', 12, 91, 1, '2025-02-20', 48, 6.92, 12, 43);
INSERT INTO pedido_compra (pedido_id, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, preco_compra, fornecedor_id, qtde_pendente) VALUES (13, '2025-02-23', 1, 'P13', 'Produto 13', 13, 99, 1, '2025-02-02', 91, 65.44, 13, 8);
INSERT INTO pedido_compra (pedido_id, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, preco_compra, fornecedor_id, qtde_pendente) VALUES (14, '2025-01-21', 1, 'P14', 'Produto 14', 14, 96, 1, '2025-01-01', 27, 21.91, 14, 69);
INSERT INTO pedido_compra (pedido_id, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, preco_compra, fornecedor_id, qtde_pendente) VALUES (15, '2025-02-04', 1, 'P15', 'Produto 15', 15, 45, 1, '2025-01-04', 1, 85.04, 15, 44);
INSERT INTO pedido_compra (pedido_id, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, preco_compra, fornecedor_id, qtde_pendente) VALUES (16, '2025-02-27', 1, 'P16', 'Produto 16', 16, 84, 1, '2025-01-14', 51, 64.17, 16, 33);
INSERT INTO pedido_compra (pedido_id, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, preco_compra, fornecedor_id, qtde_pendente) VALUES (17, '2025-01-08', 1, 'P17', 'Produto 17', 17, 22, 1, '2025-01-19', 7, 74.55, 17, 15);
INSERT INTO pedido_compra (pedido_id, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, preco_compra, fornecedor_id, qtde_pendente) VALUES (18, '2025-02-17', 1, 'P18', 'Produto 18', 18, 63, 1, '2025-01-02', 17, 24.94, 18, 46);
INSERT INTO pedido_compra (pedido_id, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, preco_compra, fornecedor_id, qtde_pendente) VALUES (19, '2025-02-19', 1, 'P19', 'Produto 19', 0, 20, 1, '2025-01-08', 0, 22.21, 19, 20);
INSERT INTO pedido_compra (pedido_id, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, preco_compra, fornecedor_id, qtde_pendente) VALUES (20, '2025-02-10', 1, 'P20', 'Produto 20', 0, 25, 1, '2025-01-15', 0, 38.51, 20, 25);
INSERT INTO pedido_compra (pedido_id, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, preco_compra, fornecedor_id, qtde_pendente) VALUES (21, '2025-02-25', 1, 'P12', 'Produto 12', 0, 12, 1, '2025-02-20', 0, 6.92, 12, 12);
INSERT INTO pedido_compra (pedido_id, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, preco_compra, fornecedor_id, qtde_pendente) VALUES (22, '2025-02-23', 1, 'P13', 'Produto 13', 0, 4, 1, '2025-02-02', 0, 65.44, 13, 4);
INSERT INTO pedido_compra (pedido_id, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, preco_compra, fornecedor_id, qtde_pendente) VALUES (23, '2025-01-21', 1, 'P14', 'Produto 14', 0, 6, 1, '2025-01-01', 0, 21.91, 14, 6);
INSERT INTO pedido_compra (pedido_id, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, preco_compra, fornecedor_id, qtde_pendente) VALUES (24, '2025-02-04', 1, 'P15', 'Produto 15', 0, 8, 1, '2025-01-04', 0, 85.04, 15, 8);
INSERT INTO pedido_compra (pedido_id, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, preco_compra, fornecedor_id, qtde_pendente) VALUES (25, '2025-02-27', 1, 'P16', 'Produto 16', 0, 9, 1, '2025-01-14', 0, 64.17, 16, 9);
INSERT INTO pedido_compra (pedido_id, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, preco_compra, fornecedor_id, qtde_pendente) VALUES (26, '2025-01-08', 1, 'P17', 'Produto 17', 0, 4, 1, '2025-01-19', 0, 74.55, 17, 4);
INSERT INTO pedido_compra (pedido_id, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, preco_compra, fornecedor_id, qtde_pendente) VALUES (27, '2025-02-17', 1, 'P18', 'Produto 18', 0, 3, 1, '2025-01-02', 0, 24.94, 18, 3);
INSERT INTO pedido_compra (pedido_id, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, preco_compra, fornecedor_id, qtde_pendente) VALUES (28, '2025-02-19', 1, 'P19', 'Produto 19', 0, 3, 1, '2025-01-08', 0, 22.21, 19, 3);
INSERT INTO pedido_compra (pedido_id, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, preco_compra, fornecedor_id, qtde_pendente) VALUES (29, '2025-02-10', 1, 'P20', 'Produto 20', 0, 2, 1, '2025-01-15', 0, 38.51, 20, 2);

-- entradas_mercadoria: 20 linhas
INSERT INTO entradas_mercadoria (data_entrada, nro_nfe, item, produto_id, descricao_produto, ordem_compra, qtde_recebida, filial_id, custo_unitario) VALUES ('2025-02-27', 'NFE1', 1, 'P1', 'Produto 1', 1, 77, 1, 84.35);
INSERT INTO entradas_mercadoria (data_entrada, nro_nfe, item, produto_id, descricao_produto, ordem_compra, qtde_recebida, filial_id, custo_unitario) VALUES ('2025-01-20', 'NFE2', 1, 'P2', 'Produto 2', 2, 64, 1, 16.66);
INSERT INTO entradas_mercadoria (data_entrada, nro_nfe, item, produto_id, descricao_produto, ordem_compra, qtde_recebida, filial_id, custo_unitario) VALUES ('2025-02-18', 'NFE3', 1, 'P3', 'Produto 3', 3, 88, 1, 90.36);
INSERT INTO entradas_mercadoria (data_entrada, nro_nfe, item, produto_id, descricao_produto, ordem_compra, qtde_recebida, filial_id, custo_unitario) VALUES ('2025-02-12', 'NFE4', 1, 'P4', 'Produto 4', 4, 4, 1, 84.68);
INSERT INTO entradas_mercadoria (data_entrada, nro_nfe, item, produto_id, descricao_produto, ordem_compra, qtde_recebida, filial_id, custo_unitario) VALUES ('2025-02-19', 'NFE5', 1, 'P5', 'Produto 5', 5, 95, 1, 98.99);
INSERT INTO entradas_mercadoria (data_entrada, nro_nfe, item, produto_id, descricao_produto, ordem_compra, qtde_recebida, filial_id, custo_unitario) VALUES ('2025-02-08', 'NFE6', 1, 'P6', 'Produto 6', 6, 41, 1, 90.29);
INSERT INTO entradas_mercadoria (data_entrada, nro_nfe, item, produto_id, descricao_produto, ordem_compra, qtde_recebida, filial_id, custo_unitario) VALUES ('2025-01-03', 'NFE7', 1, 'P7', 'Produto 7', 7, 75, 1, 27.22);
INSERT INTO entradas_mercadoria (data_entrada, nro_nfe, item, produto_id, descricao_produto, ordem_compra, qtde_recebida, filial_id, custo_unitario) VALUES ('2025-02-21', 'NFE8', 1, 'P8', 'Produto 8', 8, 25, 1, 71.1);
INSERT INTO entradas_mercadoria (data_entrada, nro_nfe, item, produto_id, descricao_produto, ordem_compra, qtde_recebida, filial_id, custo_unitario) VALUES ('2025-02-13', 'NFE9', 1, 'P9', 'Produto 9', 9, 57, 1, 19.55);
INSERT INTO entradas_mercadoria (data_entrada, nro_nfe, item, produto_id, descricao_produto, ordem_compra, qtde_recebida, filial_id, custo_unitario) VALUES ('2025-03-01', 'NFE10', 1, 'P10', 'Produto 10', 10, 7, 1, 54.39);
INSERT INTO entradas_mercadoria (data_entrada, nro_nfe, item, produto_id, descricao_produto, ordem_compra, qtde_recebida, filial_id, custo_unitario) VALUES ('2025-01-23', 'NFE11', 1, 'P11', 'Produto 11', 11, 85, 1, 91.89);
INSERT INTO entradas_mercadoria (data_entrada, nro_nfe, item, produto_id, descricao_produto, ordem_compra, qtde_recebida, filial_id, custo_unitario) VALUES ('2025-01-02', 'NFE12', 1, 'P12', 'Produto 12', 12, 12, 1, 38.53);
INSERT INTO entradas_mercadoria (data_entrada, nro_nfe, item, produto_id, descricao_produto, ordem_compra, qtde_recebida, filial_id, custo_unitario) VALUES ('2025-02-20', 'NFE13', 1, 'P13', 'Produto 13', 13, 7, 1, 60.86);
INSERT INTO entradas_mercadoria (data_entrada, nro_nfe, item, produto_id, descricao_produto, ordem_compra, qtde_recebida, filial_id, custo_unitario) VALUES ('2025-01-10', 'NFE14', 1, 'P14', 'Produto 14', 14, 92, 1, 38.48);
INSERT INTO entradas_mercadoria (data_entrada, nro_nfe, item, produto_id, descricao_produto, ordem_compra, qtde_recebida, filial_id, custo_unitario) VALUES ('2025-01-13', 'NFE15', 1, 'P15', 'Produto 15', 15, 68, 1, 95.58);
INSERT INTO entradas_mercadoria (data_entrada, nro_nfe, item, produto_id, descricao_produto, ordem_compra, qtde_recebida, filial_id, custo_unitario) VALUES ('2025-01-22', 'NFE16', 1, 'P16', 'Produto 16', 16, 89, 1, 39.46);
INSERT INTO entradas_mercadoria (data_entrada, nro_nfe, item, produto_id, descricao_produto, ordem_compra, qtde_recebida, filial_id, custo_unitario) VALUES ('2025-02-24', 'NFE17', 1, 'P17', 'Produto 17', 17, 10, 1, 10.32);
INSERT INTO entradas_mercadoria (data_entrada, nro_nfe, item, produto_id, descricao_produto, ordem_compra, qtde_recebida, filial_id, custo_unitario) VALUES ('2025-01-31', 'NFE18', 1, 'P18', 'Produto 18', 18, 48, 1, 62.56);
INSERT INTO entradas_mercadoria (data_entrada, nro_nfe, item, produto_id, descricao_produto, ordem_compra, qtde_recebida, filial_id, custo_unitario) VALUES ('2025-02-13', 'NFE19', 1, 'P19', 'Produto 19', 19, 64, 1, 84.54);
INSERT INTO entradas_mercadoria (data_entrada, nro_nfe, item, produto_id, descricao_produto, ordem_compra, qtde_recebida, filial_id, custo_unitario) VALUES ('2025-01-01', 'NFE20', 1, 'P20', 'Produto 20', 20, 6, 1, 65.7);

-- venda: 33 linhas
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (1, '2025-01-11', '08:00:00', 'P1', 5, 78.93, 1, 1, 'UN');
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (2, '2025-03-02', '08:00:00', 'P2', 7, 92.96, 1, 1, 'UN');
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (3, '2025-01-28', '08:00:00', 'P3', 9, 197.61, 1, 1, 'UN');
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (4, '2025-01-10', '08:00:00', 'P4', 38.6, 139.71, 1, 1, 'UN');
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (5, '2025-01-11', '08:00:00', 'P5', 3, 126.79, 1, 1, 'UN');
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (6, '2025-01-24', '08:00:00', 'P6', 2, 36.83, 1, 1, 'UN');
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (7, '2025-02-22', '08:00:00', 'P7', 5, 40.75, 1, 1, 'UN');
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (8, '2025-01-26', '08:00:00', 'P8', 20.04, 51.37, 1, 1, 'UN');
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (9, '2025-01-17', '08:00:00', 'P9', 6, 172.55, 1, 1, 'UN');
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (10, '2025-01-03', '08:00:00', 'P10', 90, 44.22, 1, 1, 'UN');
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (11, '2025-01-08', '08:00:00', 'P11', 6, 190.37, 1, 1, 'UN');
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (12, '2025-01-21', '08:00:00', 'P12', 2.86, 136.4, 1, 1, 'UN');
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (13, '2025-01-24', '08:00:00', 'P13', 13, 61.85, 1, 1, 'UN');
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (14, '2025-02-07', '08:00:00', 'P14', 53, 106.3, 1, 1, 'UN');
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (15, '2025-02-20', '08:00:00', 'P15', 27, 43.4, 1, 1, 'UN');
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (16, '2025-02-17', '08:00:00', 'P16', 37.11, 14.41, 1, 1, 'UN');
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (17, '2025-02-22', '08:00:00', 'P17', 3, 139.8, 1, 1, 'UN');
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (18, '2025-02-18', '08:00:00', 'P18', 5, 185.23, 1, 1, 'UN');
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (19, '2025-02-20', '08:00:00', 'P19', 10, 182.51, 1, 1, 'UN');
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (20, '2025-02-28', '08:00:00', 'P20', 2, 68.54, 1, 1, 'UN');
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (21, '2025-01-24', '08:00:00', 'P21', 25, 61.85, 1, 1, 'UN');
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (22, '2025-02-07', '08:00:00', 'P22', 6, 106.3, 1, 1, 'UN');
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (23, '2025-02-20', '08:00:00', 'P23', 7, 43.4, 1, 1, 'UN');
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (24, '2025-02-17', '08:00:00', 'P24', 4, 14.41, 1, 1, 'UN');
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (25, '2025-02-22', '08:00:00', 'P25', 8, 139.8, 1, 1, 'UN');
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (26, '2025-02-18', '08:00:00', 'P26', 3.11, 185.23, 1, 1, 'UN');
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (27, '2025-02-20', '08:00:00', 'P27', 3, 182.51, 2, 1, 'UN');
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (28, '2025-03-28', '08:00:00', 'P28', 6, 68.54, 3, 1, 'UN');
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (29, '2025-03-17', '08:00:00', 'P24', 5, 14.41, 1, 1, 'UN');
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (30, '2025-03-22', '08:00:00', 'P25', 3, 139.8, 1, 1, 'UN');
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (31, '2025-03-18', '08:00:00', 'P26', 4, 185.23, 1, 1, 'UN');
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (32, '2025-03-20', '08:00:00', 'P27', 2, 182.51, 2, 1, 'UN');
INSERT INTO venda (venda_id, data_emissao, horariomov, produto_id, qtde_vendida, valor_unitario, filial_id, item, unidade_medida) VALUES (33, '2025-03-28', '08:00:00', 'P28', 1, 68.54, 3, 1, 'UN');

-- stg_pedido_compra_extra: 9 linhas
INSERT INTO stg_pedido_compra_extra (linha_planilha, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, qtde_pendente, preco_compra) VALUES (22, '2025-02-25', 1, 'P12', 'Produto 12', 12, 91, 1, '2025-02-20', 48, 43, 6.92);
INSERT INTO stg_pedido_compra_extra (linha_planilha, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, qtde_pendente, preco_compra) VALUES (23, '2025-02-23', 1, 'P13', 'Produto 13', 13, 99, 1, '2025-02-02', 91, 8, 65.44);
INSERT INTO stg_pedido_compra_extra (linha_planilha, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, qtde_pendente, preco_compra) VALUES (24, '2025-01-21', 1, 'P14', 'Produto 14', 14, 96, 1, '2025-01-01', 27, 69, 21.91);
INSERT INTO stg_pedido_compra_extra (linha_planilha, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, qtde_pendente, preco_compra) VALUES (25, '2025-02-04', 1, 'P15', 'Produto 15', 15, 45, 1, '2025-01-04', 1, 44, 85.04);
INSERT INTO stg_pedido_compra_extra (linha_planilha, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, qtde_pendente, preco_compra) VALUES (26, '2025-02-27', 1, 'P16', 'Produto 16', 16, 84, 1, '2025-01-14', 51, 33, 64.17);
INSERT INTO stg_pedido_compra_extra (linha_planilha, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, qtde_pendente, preco_compra) VALUES (27, '2025-01-08', 1, 'P17', 'Produto 17', 17, 22, 1, '2025-01-19', 7, 15, 74.55);
INSERT INTO stg_pedido_compra_extra (linha_planilha, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, qtde_pendente, preco_compra) VALUES (28, '2025-02-17', 1, 'P18', 'Produto 18', 18, 63, 1, '2025-01-02', 17, 46, 24.94);
INSERT INTO stg_pedido_compra_extra (linha_planilha, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, qtde_pendente, preco_compra) VALUES (29, '2025-02-19', 1, 'P19', 'Produto 19', 19, 40, 1, '2025-01-08', 0, 40, 22.21);
INSERT INTO stg_pedido_compra_extra (linha_planilha, data_pedido, item, produto_id, descricao_produto, ordem_compra, qtde_pedida, filial_id, data_entrega, qtde_entregue, qtde_pendente, preco_compra) VALUES (30, '2025-02-10', 1, 'P20', 'Produto 20', 20, 86, 1, '2025-01-15', 78, 8, 38.51);

COMMIT;
