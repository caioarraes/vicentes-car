"""Gera docs/balanceamento.xlsx a partir dos .tres do jogo (fonte da verdade dos números, AR4).

Aba "Modelo": entradas (azul) lidas dos arquivos do jogo + suposições de jogo (amarelo),
e as contas de uma semana em fórmulas. Aba "Cenários": horas por dia × sobra semanal.
Aba "Bot": o que o bot de teste observou (referência, não fórmula).
Uso:  python tools/gen_balance_sheet.py   (depois recalcular, ver memoria/economia.md)
"""
import os
import re

from openpyxl import Workbook
from openpyxl.comments import Comment
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side

ROOT = os.path.join(os.path.dirname(__file__), "..")
GAME = os.path.join(ROOT, "game")
OUT = os.path.join(ROOT, "docs", "balanceamento.xlsx")

FONT = "Arial"
BLUE = Font(name=FONT, color="0000FF")
BLACK = Font(name=FONT, color="000000")
BOLD = Font(name=FONT, bold=True)
TITLE = Font(name=FONT, bold=True, size=14)
YELLOW = PatternFill("solid", fgColor="FFFF00")
HEAD = PatternFill("solid", fgColor="D9E1F2")
THIN = Border(bottom=Side(style="thin", color="999999"))
MONEY = '"$"#,##0.00;("$"#,##0.00);-'
NUM = "#,##0.00"


def tres_values(rel_path: str, script_rel: str) -> dict:
    """Valores do .tres; o que não estiver no .tres vem do padrão no script (.gd)."""
    vals = {}
    gd = open(os.path.join(GAME, script_rel), encoding="utf-8").read()
    for m in re.finditer(r"@export(?:_range\([^)]*\))?\s+var\s+(\w+)\s*:\s*\w+\s*=\s*([-\d.]+)", gd):
        vals[m.group(1)] = float(m.group(2))
    tres = open(os.path.join(GAME, rel_path), encoding="utf-8").read()
    for m in re.finditer(r"^(\w+)\s*=\s*([-\d.]+)\s*$", tres, re.M):
        vals[m.group(1)] = float(m.group(2))
    return vals


def main():
    ride = tres_values("features/rides/data/ride_config.tres", "features/rides/data/ride_config.gd")
    eco = tres_values("features/economy/data/economy_config.tres", "features/economy/data/economy_config.gd")
    player = tres_values("features/player/data/player_config.tres", "features/player/data/player_config.gd")
    car = tres_values("core/data/cars/rental_gasolina.tres", "core/data/car_data.gd")
    fuel = tres_values("core/data/fuels/gasolina.tres", "core/data/fuel_data.gd")
    city = tres_values("core/data/city_layout.tres", "core/data/city_layout.gd")
    newgame = tres_values("core/state/new_game_config.tres", "core/state/new_game_config.gd")

    wb = Workbook()
    ws = wb.active
    ws.title = "Modelo"
    ws.column_dimensions["A"].width = 46
    ws.column_dimensions["B"].width = 14
    ws.column_dimensions["C"].width = 70
    ws["A1"] = "Vicente's Car — balanceamento da economia"
    ws["A1"].font = TITLE
    ws["A2"] = ("Azul = valor lido do jogo (.tres). Amarelo = suposição de como o jogador joga: edite à vontade. "
                "Preto = fórmula. Mudou um número no jogo? Rode tools/gen_balance_sheet.py de novo.")
    ws["A2"].font = Font(name=FONT, italic=True, size=9)
    ws["A2"].alignment = Alignment(wrap_text=True)
    ws.merge_cells("A2:C2")
    ws.row_dimensions[2].height = 28

    rows = {}
    r = 4

    def section(title):
        nonlocal r
        r += 1
        for col in "ABC":
            ws[f"{col}{r}"].fill = HEAD
        ws[f"A{r}"] = title
        ws[f"A{r}"].font = BOLD
        r += 1

    def line(key, label, value, note, kind="input", fmt=NUM):
        nonlocal r
        ws[f"A{r}"] = label
        ws[f"A{r}"].font = BLACK
        c = ws[f"B{r}"]
        c.value = value
        c.number_format = fmt
        if kind == "input":
            c.font = BLUE
        elif kind == "assume":
            c.font = BLUE
            c.fill = YELLOW
        else:
            c.font = BLACK
        ws[f"C{r}"] = note
        ws[f"C{r}"].font = Font(name=FONT, size=9, color="555555")
        ws[f"A{r}"].border = ws[f"B{r}"].border = ws[f"C{r}"].border = THIN
        rows[key] = f"$B${r}"
        r += 1

    section("Entradas do jogo")
    line("base", "Tarifa base ($)", ride["base_fare_cents"] / 100, "ride_config.tres · base_fare_cents", fmt=MONEY)
    line("perkm", "Tarifa por km ($)", ride["per_km_cents"] / 100, "ride_config.tres · per_km_cents", fmt=MONEY)
    line("wait", "Espera pelo passageiro (min)", ride["pickup_wait_minutes"], "ride_config.tres")
    line("minkm", "Minutos por km", city["minutes_per_km"], "city_layout.tres")
    line("kml", "Rendimento do carro (km/L)", car["km_per_liter"], "cars/rental_gasolina.tres")
    line("fuelp", "Gasolina ($/L)", fuel["price_per_liter_cents"] / 100, "fuels/gasolina.tres", fmt=MONEY)
    line("rent", "Aluguel do carro ($/dia)", car["daily_rent_cents"] / 100, "cars/rental_gasolina.tres", fmt=MONEY)
    line("wear", "Desgaste por km (fração)", car["wear_per_km"], "cars/rental_gasolina.tres", fmt="0.0000")
    line("repair", "Conserto do desgaste total ($)", car["repair_cost_cents"] / 100, "cars/rental_gasolina.tres", fmt=MONEY)
    line("meal", "Refeição ($)", player["meal_cost_cents"] / 100, "player_config.gd/.tres", fmt=MONEY)
    line("house", "Aluguel da casa ($ a cada N dias)", eco["house_rent_cents"] / 100, "economy_config", fmt=MONEY)
    line("inst", "Parcela do Vargas ($ a cada N dias)", eco["installment_cents"] / 100, "economy_config", fmt=MONEY)
    line("every", "Dias entre parcelas", eco["installment_every_days"], "economy_config", fmt="0")
    line("tipmin", "Gorjeta do app mínima ($)", eco["app_tip_min_cents"] / 100, "economy_config", fmt=MONEY)
    line("tipmax", "Gorjeta do app máxima ($)", eco["app_tip_max_cents"] / 100, "economy_config", fmt=MONEY)
    line("debt", "Dívida inicial ($)", newgame["start_debt_cents"] / 100, "new_game_config.tres", fmt=MONEY)

    section("Suposições de como o jogador joga (edite)")
    line("ridekm", "Km médio da corrida", 3.7, "Média de distância Manhattan entre pontos sorteados no mapa 12×8 (0,5 km/quarteirão).", "assume")
    line("pickkm", "Km médio até o passageiro (não pago)", 2.5, "Oferta só aparece até 4 km; a média fica perto de 2,5 km.", "assume")
    line("hours", "Horas trabalhando por dia", 14, "Bot com 'dormir até as 7h' trabalhou ~14 h/dia (07h–21h).", "assume")
    line("overhead", "Tempo perdido (esperar oferta, comer, posto)", 0.25, "Fração das horas sem corrida.", "assume", "0%")
    line("mood", "Humor médio (0–100)", 55, "Com folga quando o humor cai abaixo de 35, o bot ficou entre 40 e 69.", "assume", "0")
    line("meals", "Refeições por dia", 2, "Fome sobe 6/h acordado; cada refeição tira 50.", "assume", "0")

    section("Uma corrida (fórmulas)")
    line("fare", "Tarifa da corrida ($)", f"={rows['base']}+{rows['perkm']}*{rows['ridekm']}", "", "calc", MONEY)
    line("km", "Km rodados (ida + corrida)", f"={rows['ridekm']}+{rows['pickkm']}", "", "calc")
    line("fuelc", "Combustível ($)", f"={rows['km']}/{rows['kml']}*{rows['fuelp']}", "", "calc", MONEY)
    line("tip", "Gorjeta esperada ($)", f"=MIN(MAX({rows['mood']}/100,0),1)*({rows['tipmin']}+{rows['tipmax']})/2*IF({rows['mood']}<30,0.5,1)",
         "Chance = humor/100; valor médio entre mín. e máx.; metade com humor < 30.", "calc", MONEY)
    line("wearc", "Desgaste ($)", f"={rows['km']}*{rows['wear']}*{rows['repair']}", "Custo de oficina que cada corrida gera.", "calc", MONEY)
    line("profit", "Lucro por corrida ($)", f"={rows['fare']}+{rows['tip']}-{rows['fuelc']}-{rows['wearc']}", "", "calc", MONEY)
    line("minutes", "Minutos por corrida", f"={rows['km']}*{rows['minkm']}+{rows['wait']}", "", "calc")

    section("Um dia e uma semana (fórmulas)")
    line("rides", "Corridas por dia", f"=IF({rows['minutes']}>0,{rows['hours']}*60*(1-{rows['overhead']})/{rows['minutes']},0)", "", "calc", "0.0")
    line("dayprofit", "Lucro das corridas por dia ($)", f"={rows['rides']}*{rows['profit']}", "", "calc", MONEY)
    line("dayfixed", "Custos fixos por dia ($)", f"={rows['rent']}+{rows['meals']}*{rows['meal']}", "Aluguel do carro + comida.", "calc", MONEY)
    line("daynet", "Sobra por dia ($)", f"={rows['dayprofit']}-{rows['dayfixed']}", "", "calc", MONEY)
    line("weeknet", "Sobra por período de parcela ($)", f"={rows['daynet']}*{rows['every']}-{rows['house']}", "Antes de pagar a parcela.", "calc", MONEY)
    line("surplus", "Sobra depois da parcela ($)", f"={rows['weeknet']}-{rows['inst']}",
         "Meta do aperto: um pouco acima de zero para quem joga direito.", "calc", MONEY)
    line("weeks", "Períodos para quitar a dívida (só com a parcela)", f"=IF({rows['inst']}>0,{rows['debt']}/{rows['inst']},0)", "", "calc", "0.0")
    ws[rows["surplus"].replace("$", "")].font = Font(name=FONT, bold=True)

    # --- Cenários
    sc = wb.create_sheet("Cenários")
    sc.column_dimensions["A"].width = 22
    for col in "BCDE":
        sc.column_dimensions[col].width = 18
    sc["A1"] = "Horas por dia × resultado (mesmas suposições da aba Modelo)"
    sc["A1"].font = TITLE
    heads = ["Horas/dia", "Corridas/dia", "Sobra/dia ($)", "Sobra no período ($)", "Depois da parcela ($)"]
    for i, h in enumerate(heads):
        c = sc.cell(row=3, column=i + 1, value=h)
        c.font = BOLD
        c.fill = HEAD
    m = "Modelo!"
    for i, h in enumerate([8, 10, 12, 14, 16]):
        row = 4 + i
        sc.cell(row=row, column=1, value=h).font = BLUE
        sc.cell(row=row, column=2, value=f"=IF({m}{rows['minutes']}>0,A{row}*60*(1-{m}{rows['overhead']})/{m}{rows['minutes']},0)").number_format = "0.0"
        sc.cell(row=row, column=3, value=f"=B{row}*{m}{rows['profit']}-{m}{rows['dayfixed']}").number_format = MONEY
        sc.cell(row=row, column=4, value=f"=C{row}*{m}{rows['every']}-{m}{rows['house']}").number_format = MONEY
        sc.cell(row=row, column=5, value=f"=D{row}-{m}{rows['inst']}").number_format = MONEY
        for col in range(2, 6):
            sc.cell(row=row, column=col).font = Font(name=FONT, color="008000")
    sc["A10"] = "Verde = fórmula que usa a aba Modelo. Horas em azul: pode trocar."
    sc["A10"].font = Font(name=FONT, italic=True, size=9)

    # --- Bot
    bt = wb.create_sheet("Bot")
    bt.column_dimensions["A"].width = 34
    bt.column_dimensions["B"].width = 90
    bt["A1"] = "O que o bot de teste observou (referência, valores fixos)"
    bt["A1"].font = TITLE
    obs = [
        ("Rodada 1 (antes do aperto)", "~35–50 corridas/dia, $500–700 brutos/dia; humor sempre 100. Fácil demais."),
        ("Rodada 2 (tarifa menor, cansaço rápido)", "Piorou: cansar mais rápido = dias de 18–20 h. O limite tem que ser o relógio."),
        ("Rodada 3 (dormir até as 7h)", "~14 h de trabalho, ~40 corridas/dia. Semana 2: $615 → $550 depois da parcela. Humor caiu a 10."),
        ("Rodada 4 (com folga)", "2 folgas em 15 dias; humor 40–69; 2ª semana ainda apertada."),
    ]
    for i, (a, b) in enumerate(obs):
        bt.cell(row=3 + i, column=1, value=a).font = BOLD
        bt.cell(row=3 + i, column=2, value=b).font = BLACK
    bt["A8"] = "Fonte: memoria/economia.md (registros das rodadas, 2026-11-28)."
    bt["A8"].font = Font(name=FONT, italic=True, size=9)

    for sheet in wb.worksheets:
        for row in sheet.iter_rows():
            for c in row:
                if c.font is None or c.font.name != FONT:
                    c.font = Font(name=FONT, bold=c.font.bold if c.font else False,
                                  color=c.font.color if c.font else None, size=c.font.size if c.font else 11)
    ws[rows["ridekm"].replace("$", "")].comment = Comment("Suposição: média de distância no mapa 12×8.", "Claude")

    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    wb.save(OUT)
    print("ok", OUT, "| linhas:", {k: v for k, v in rows.items() if k in ("profit", "surplus", "rides")})


if __name__ == "__main__":
    main()
