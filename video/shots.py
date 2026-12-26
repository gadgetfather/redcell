"""Takes the real window's pictures again: python3 video/shots.py REDCELL_APP REDCELL_CLI

Makes six Excel files with the command line tool, and has the app draw each of them without a screen.
"""
import json
import pathlib
import random
import subprocess
import sys
import tempfile

APP, CLI = sys.argv[1:3]
ASSETS = pathlib.Path(__file__).parent / "assets"
OUT = pathlib.Path(tempfile.mkdtemp())
DAYS = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]


def edit(name, edits, source=None):
    if source is None:
        source = OUT / "blank.csv"
        source.write_text("\n")
    script = OUT / "edits.json"
    script.write_text(json.dumps(edits))
    path = OUT / name
    path.parent.mkdir(exist_ok=True)
    subprocess.run([CLI, "edit", source, script, "--out", path], check=True, stdout=subprocess.DEVNULL)
    return path


def put(at, values):
    return {"op": "set", "range": at, "values": values}


def look(at, **how):
    return {"op": "format", "range": at, **how}


def chart(at, kind, title, x, y, width, height):
    return {"op": "chart", "range": at, "kind": kind, "title": title, "x": x, "y": y, "width": width, "height": height}


def place(name, goal, units, row):
    return [name, goal, units, f"=C{row}/C$7", f'=IF(C{row}>=B{row},"Met","Short")']


random.seed(4)
drive = edit("Blood drive.xlsx", [
    put("A1", [
        ["Blood drive", "Goal", "Units", "Share", "Status"],
        place("Library", 40, 44, 2), place("Town hall", 60, 57, 3), place("High school", 75, 76, 4), place("Fire station", 35, 30, 5),
        [None] * 5, ["Total", "=SUM(B2:B5)", "=SUM(C2:C5)", "=SUM(D2:D5)", '=IF(C7>=B7,"Met","Short")'],
    ]),
    look("A1:E1", bold=True), look("A7:E7", bold=True), look("D2:D7", format="percent", decimals=0),
    look("B1:E1", align="right"), look("E2:E7", align="right"),
    chart("A1:C5", "column", "Blood drive", 516, 16, 376, 300),
])
# The very edit that the film shows.
after = edit("after/Blood drive.xlsx", [{"op": "set", "cell": "C3", "value": 82}], drive)

months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug"]
beans = [120, 135, 128, 150, 171, 166, 190, 212]
cups = [88, 97, 104, 99, 121, 140, 151, 170]
coffee = edit("Coffee shop.xlsx", [
    put("A1", [["Month", "Beans", "Cups"]] + [list(row) for row in zip(months, beans, cups)]), look("A1:C1", bold=True),
    chart("A1:C9", "column", "Coffee shop", 322, 14, 566, 214), chart("A1:C9", "line", "By month", 322, 240, 278, 160),
    chart("A1:C9", "area", "Together", 610, 240, 278, 160),
])

sold = [["Date", "Shop", "Item", "Sold"]]
for i in range(60):
    day = f"2026-0{1 + i // 9}-{1 + i % 27:02d}"
    sold.append([day, random.choice(["North", "South", "Harbour"]), random.choice(["Coffee", "Tea", "Cake"]), random.randint(4, 40)])
rows = edit("list.redcell", [put("A1", sold), look("A1:D1", bold=True)])
pivot = edit("Sales by shop.xlsx", [
    {"op": "pivot", "range": "A1:D61", "rows": ["Shop"], "columns": ["Item"], "value": "Sold", "name": "Pivot"},
    {"op": "moveSheet", "sheet": "Pivot", "to": 1},
], rows)
fewer = edit("Sales.xlsx", [{"op": "filter", "range": "A1:D61", "show": {"Shop": ["Harbour"], "Item": ["Coffee"]}}], rows)

hours = [["Hour"] + DAYS]
for h in range(7, 22):
    busy = [10 + 60 * max(0, 1 - abs(h - (12 if d < 5 else 14)) / 7) + random.randint(0, 18) for d in range(7)]
    hours.append([f"{(h - 1) % 12 + 1} {'am' if h < 12 else 'pm'}"] + [int(n) for n in busy])
heat = edit("Visitors.xlsx", [
    put("A1", hours), look("A1:H1", bold=True),
    {"op": "highlight", "range": "B2:H16", "when": "scale", "low": "#2a0a0c", "high": "#c8321f"},
])

for i, path in enumerate([drive, after, coffee, pivot, fewer, heat]):
    subprocess.run([APP, "--headless-render", ASSETS / f"app{i}.png", "--frames", "4", "--size", "960x540", "--dark", path], check=True)
