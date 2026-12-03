"""Importa dados/base_teste.xlsx para o banco criado por sql/01_ddl_postgres.sql.

Dois modos:
  python scripts/importar.py
      Carrega direto no PostgreSQL (requer psycopg2). A conexão usa as variáveis
      padrão PGHOST, PGPORT, PGDATABASE, PGUSER e PGPASSWORD.
  python scripts/importar.py --gerar-sql sql/05_carga_dados.sql
      Apenas gera os INSERTs (para psql, DBeaver ou MySQL). Não requer driver.

Regras: tudo ou nada (uma única transação), nenhum valor é inventado, qualquer
dado inesperado interrompe a carga e as contagens são conferidas antes do COMMIT.
Os dados são importados como estão na planilha; só mudam tipo e formato.
"""
import argparse
import re
import sys
from datetime import date, datetime, timedelta
from decimal import Decimal
from pathlib import Path

import openpyxl

RAIZ = Path(__file__).resolve().parent.parent


class ErroImportacao(Exception):
    pass


# ── Conversores (levantam erro em vez de devolver NULL em silêncio) ─────────
def vazio(v):
    return v is None or (isinstance(v, str) and not v.strip())


def texto(v):
    return None if vazio(v) else str(v).strip()


def inteiro(v):
    if vazio(v):
        return None
    d = Decimal(str(v).strip())
    if d != d.to_integral_value():
        raise ValueError(f"esperado inteiro, veio {v!r}")
    return int(d)


def numero(casas):
    def converter(v):
        if vazio(v):
            return None
        d = Decimal(str(v).strip())
        if d != round(d, casas):
            raise ValueError(f"{v!r} tem mais de {casas} casas decimais")
        return d
    return converter


quantidade = numero(3)
dinheiro = numero(4)


def data(v):
    """Aceita célula de data (caso desta planilha) ou número serial do Excel."""
    if vazio(v):
        return None
    if isinstance(v, datetime):
        return v.date()
    if isinstance(v, date):
        return v
    if isinstance(v, (int, float)) and not isinstance(v, bool):
        return (datetime(1899, 12, 30) + timedelta(days=int(v))).date()
    raise ValueError(f"data não reconhecida: {v!r}")


def horario(v):
    t = texto(v)
    if t is None:
        return None
    datetime.strptime(t, "%H:%M:%S")
    return t


def codigo_fornecedor(v):
    """'F8' -> 8. Premissa a confirmar com o cliente (ver documentação)."""
    t = texto(v)
    if t is None:
        return None
    m = re.fullmatch(r"F([1-9]\d*)", t)
    if not m:
        raise ValueError(f"código de fornecedor fora do padrão F<número>: {v!r}")
    return int(m.group(1))


# ── Mapeamento: (coluna na planilha, coluna no banco, conversor, obrigatória) ─
ABAS = {
    "fornecedor": [
        ("idfornecedor", "idfornecedor", codigo_fornecedor, True),
        ("razao_social", "razao_social", texto, True),
    ],
    "produtos_filial": [
        ("filial_id", "filial_id", inteiro, True),
        ("idproduto", "produto_id", texto, True),
        ("descricao", "descricao", texto, True),
        ("estoque", "estoque", quantidade, True),
        ("preco_unitario", "preco_unitario", dinheiro, True),
        ("preco_compra", "preco_compra", dinheiro, True),
        ("preco_venda", "preco_venda", dinheiro, True),
        ("idfornecedor", "idfornecedor", codigo_fornecedor, False),
    ],
    "pedido_compra": [
        ("pedido_id", "pedido_id", inteiro, True),
        ("data_pedido", "data_pedido", data, False),
        ("item", "item", inteiro, True),
        ("produto_id", "produto_id", texto, True),
        ("descricao_produto", "descricao_produto", texto, False),
        ("ordem_compra", "ordem_compra", inteiro, True),
        ("qtde_pedida", "qtde_pedida", quantidade, False),
        ("filial_id", "filial_id", inteiro, False),
        ("data_entrega", "data_entrega", data, False),
        ("qtde_entregue", "qtde_entregue", quantidade, True),
        ("preco_compra", "preco_compra", dinheiro, False),
        ("fornecedor_id", "fornecedor_id", inteiro, False),
    ],
    "entradas_mercadoria": [
        ("data_entrada", "data_entrada", data, False),
        ("nro_nfe", "nro_nfe", texto, True),
        ("item", "item", inteiro, True),
        ("produto_id", "produto_id", texto, True),
        ("descricao_produto", "descricao_produto", texto, False),
        ("ordem_compra", "ordem_compra", inteiro, True),
        ("qtde_recebida", "qtde_recebida", quantidade, False),
        ("filial_id", "filial_id", inteiro, False),
        ("custo_unitario", "custo_unitario", dinheiro, True),
    ],
    "venda": [
        ("venda_id", "venda_id", inteiro, True),
        ("data_emissao", "data_emissao", data, True),
        ("horariomov", "horariomov", horario, True),
        ("produto_id", "produto_id", texto, True),
        ("qtde_vendida", "qtde_vendida", quantidade, False),
        ("valor_unitario", "valor_unitario", dinheiro, True),
        ("filial_id", "filial_id", inteiro, True),
        ("item", "item", inteiro, True),
        ("unidade_medida", "unidade_medida", texto, False),
    ],
}

CHAVES = {
    "fornecedor": ("idfornecedor",),
    "produtos_filial": ("filial_id", "produto_id"),
    "pedido_compra": ("pedido_id", "produto_id", "item"),
    "entradas_mercadoria": ("ordem_compra", "item", "produto_id", "nro_nfe"),
    "venda": ("filial_id", "venda_id", "data_emissao", "produto_id", "item", "horariomov"),
}

# Bloco solto (sem cabeçalho) nas colunas M:W da aba pedido_compra.
BLOCO_EXTRA = [
    ("data_pedido", data), ("item", inteiro), ("produto_id", texto),
    ("descricao_produto", texto), ("ordem_compra", inteiro),
    ("qtde_pedida", quantidade), ("filial_id", inteiro), ("data_entrega", data),
    ("qtde_entregue", quantidade), ("qtde_pendente", quantidade),
    ("preco_compra", dinheiro),
]

# Totais conferidos no banco antes do COMMIT: (tabela, expressão SQL, função em Python)
TOTAIS = [
    ("venda", "SUM(qtde_vendida)", lambda r: r["qtde_vendida"] or 0),
    ("venda", "SUM(qtde_vendida * valor_unitario)",
     lambda r: (r["qtde_vendida"] or 0) * r["valor_unitario"]),
    ("pedido_compra", "SUM(qtde_pedida)", lambda r: r["qtde_pedida"] or 0),
    ("pedido_compra", "SUM(qtde_entregue)", lambda r: r["qtde_entregue"]),
    ("entradas_mercadoria", "SUM(qtde_recebida)", lambda r: r["qtde_recebida"] or 0),
    ("produtos_filial", "SUM(estoque)", lambda r: r["estoque"]),
]


# ── Leitura e validação da planilha ─────────────────────────────────────────
def converter_celula(aba, linha, coluna, funcao, valor):
    try:
        return funcao(valor)
    except Exception as e:
        raise ErroImportacao(f"{aba}, linha {linha}, coluna {coluna}: {e}") from e


def ler_planilha(caminho):
    wb = openpyxl.load_workbook(caminho, read_only=False, data_only=True)
    faltando = set(ABAS) - set(wb.sheetnames)
    if faltando:
        raise ErroImportacao(f"abas ausentes: {sorted(faltando)}")

    tabelas = {nome: [] for nome in ABAS}
    tabelas["stg_pedido_compra_extra"] = []

    for aba, mapa in ABAS.items():
        linhas = wb[aba].iter_rows(values_only=True)
        cabecalho = [texto(c) for c in next(linhas)]
        esperado = [m[0] for m in mapa]
        n = len(esperado)
        if cabecalho[:n] != esperado or any(cabecalho[n:]):
            raise ErroImportacao(f"{aba}: cabeçalho inesperado: {cabecalho}")

        for num, valores in enumerate(linhas, start=2):
            principais, resto = valores[:n], list(valores[n:])

            if aba == "pedido_compra":
                bloco, resto = resto[:len(BLOCO_EXTRA)], resto[len(BLOCO_EXTRA):]
                if not all(vazio(v) for v in bloco):
                    reg = {"linha_planilha": num}
                    for (col, funcao), v in zip(BLOCO_EXTRA, bloco):
                        reg[col] = converter_celula(aba, num, f"extra:{col}", funcao, v)
                    tabelas["stg_pedido_compra_extra"].append(reg)

            if not all(vazio(v) for v in resto):
                raise ErroImportacao(f"{aba}, linha {num}: dados em coluna sem cabeçalho: {resto}")
            if all(vazio(v) for v in principais):
                continue

            reg = {}
            for (origem, destino, funcao, obrigatoria), v in zip(mapa, principais):
                reg[destino] = converter_celula(aba, num, origem, funcao, v)
                if obrigatoria and reg[destino] is None:
                    raise ErroImportacao(f"{aba}, linha {num}: {origem} é obrigatório")
            if aba == "fornecedor":
                reg["codigo_origem"] = texto(principais[0])
            if aba == "pedido_compra":
                p, e = reg["qtde_pedida"], reg["qtde_entregue"]
                reg["qtde_pendente"] = p - e if p is not None else Decimal(0)
            tabelas[aba].append(reg)

    validar(tabelas)
    return tabelas


def validar(tabelas):
    for tabela, chave in CHAVES.items():
        vistos = set()
        for reg in tabelas[tabela]:
            k = tuple(reg[c] for c in chave)
            if k in vistos:
                raise ErroImportacao(f"{tabela}: chave duplicada {chave} = {k}")
            vistos.add(k)
    ids = {r["idfornecedor"] for r in tabelas["fornecedor"]}
    for tabela, coluna in (("produtos_filial", "idfornecedor"), ("pedido_compra", "fornecedor_id")):
        orfaos = sorted({r[coluna] for r in tabelas[tabela] if r[coluna] is not None} - ids)
        if orfaos:
            raise ErroImportacao(f"{tabela}.{coluna}: fornecedores inexistentes {orfaos}")


# ── Geração dos comandos ────────────────────────────────────────────────────
def literal(v):
    if v is None:
        return "NULL"
    if isinstance(v, (int, Decimal)):
        return str(v)
    t = v.isoformat() if isinstance(v, date) else str(v)
    if "\\" in t:  # PostgreSQL e MySQL tratam a barra invertida de formas diferentes
        raise ErroImportacao(f"texto com barra invertida não suportado: {t!r}")
    return "'" + t.replace("'", "''") + "'"


def gerar_sql(tabelas, destino):
    saida = [
        "-- Gerado por scripts/importar.py. Executar após o DDL, em tabelas vazias.",
        "-- PostgreSQL: psql -v ON_ERROR_STOP=1 -d <banco> -f sql/05_carga_dados.sql",
        "BEGIN;",
    ]
    for tabela, registros in tabelas.items():
        saida.append(f"\n-- {tabela}: {len(registros)} linhas")
        for r in registros:
            saida.append(f"INSERT INTO {tabela} ({', '.join(r)}) VALUES "
                         f"({', '.join(literal(v) for v in r.values())});")
    saida.append("\nCOMMIT;\n")
    Path(destino).write_text("\n".join(saida), encoding="utf-8")
    print(f"SQL gerado em {destino}")
    for tabela, registros in tabelas.items():
        print(f"  {tabela:<24} {len(registros):>4} linhas")


def carregar(tabelas):
    try:
        import psycopg2
    except ImportError:
        raise ErroImportacao("psycopg2 não instalado. Instale-o ou use --gerar-sql.")

    conn = psycopg2.connect(application_name="importar_lojas")
    try:
        cur = conn.cursor()
        for tabela in tabelas:
            cur.execute(f"SELECT COUNT(*) FROM {tabela}")
            if int(cur.fetchone()[0]):
                raise ErroImportacao(f"a tabela {tabela} não está vazia; carga cancelada")

        for tabela, registros in tabelas.items():
            for r in registros:
                marcas = ", ".join(["%s"] * len(r))
                cur.execute(f"INSERT INTO {tabela} ({', '.join(r)}) VALUES ({marcas})",
                            tuple(r.values()))

        print(f"{'tabela':<24}{'planilha':>9}{'banco':>7}")
        for tabela, registros in tabelas.items():
            cur.execute(f"SELECT COUNT(*) FROM {tabela}")
            no_banco = int(cur.fetchone()[0])
            print(f"{tabela:<24}{len(registros):>9}{no_banco:>7}")
            if no_banco != len(registros):
                raise ErroImportacao(f"contagem divergente em {tabela}")
        for tabela, expressao, funcao in TOTAIS:
            esperado = sum((funcao(r) for r in tabelas[tabela]), Decimal(0))
            cur.execute(f"SELECT {expressao} FROM {tabela}")
            obtido = Decimal(str(cur.fetchone()[0]))
            if obtido != esperado:
                raise ErroImportacao(f"{tabela} {expressao}: planilha {esperado}, banco {obtido}")
            print(f"  conferido {tabela}.{expressao} = {obtido.normalize():f}")

        conn.commit()
        print("\nImportação concluída e conferida (COMMIT).")
    except Exception:
        conn.rollback()
        raise
    finally:
        conn.close()


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--arquivo", default=RAIZ / "dados" / "base_teste.xlsx")
    ap.add_argument("--gerar-sql", metavar="SAIDA.sql")
    args = ap.parse_args()
    try:
        tabelas = ler_planilha(args.arquivo)
        extra = len(tabelas["stg_pedido_compra_extra"])
        if extra:
            print(f"AVISO: {extra} linhas com bloco solto (M:W) em pedido_compra -> "
                  "stg_pedido_compra_extra (quarentena)\n")
        if args.gerar_sql:
            gerar_sql(tabelas, args.gerar_sql)
        else:
            carregar(tabelas)
    except Exception as e:
        print(f"\nFALHA: {e}\nNada foi gravado.", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
