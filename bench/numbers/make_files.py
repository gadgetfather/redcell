"""Writes the files that run.sh times: make_files.py FOLDER. The same every time."""
import csv
import datetime
import json
import os
import random
import sys

random.seed(1)
os.chdir(sys.argv[1])
WORDS = ["Paper", "Ink", "Travel", "Rent", "Lamp", "Coffee", "Desk", "Cable", "Screen", "Chair"]
CITIES = ["Pune", "Mumbai", "Delhi", "Oslo", "Lima"]


def save(path, name, cells):
    with open(path, "w") as f:
        json.dump({"format": "redcell", "sheets": [{"name": name, "cells": cells}]}, f)


# B: 100,000 rows of numbers, texts and dates, the first a header.
with open("B.csv", "w", newline="") as f:
    w = csv.writer(f)
    w.writerow(["ID", "Date", "Item", "City", "Quantity", "Price", "Total", "Note", "Paid on", "Score"])
    for i in range(1, 100_000):
        day = datetime.date(2015, 1, 1) + datetime.timedelta(days=random.randrange(3650))
        quantity, price = random.randrange(1, 50), round(random.uniform(1, 900), 2)
        w.writerow([i, day, random.choice(WORDS), random.choice(CITIES), quantity, price, round(quantity * price, 2),
                    f"note {random.randrange(99999)}", day + datetime.timedelta(days=30), round(random.random(), 4)])

# A: 100 rows with a few formulas.
cells = {c + "1": h for c, h in zip("ABCDEFGH", ["Item", "Qty", "Price", "Total", "Tax", "Sum", "Half", "Note"])}
for r in range(2, 101):
    cells.update({
        f"A{r}": random.choice(WORDS), f"B{r}": random.randrange(1, 50), f"C{r}": round(random.uniform(1, 99), 2),
        f"D{r}": {"formula": f"=B{r}*C{r}"}, f"E{r}": {"formula": f"=D{r}*0.18"}, f"F{r}": {"formula": f"=D{r}+E{r}"},
        f"G{r}": {"formula": f"=F{r}/2"}, f"H{r}": f"note {r}",
    })
save("A.redcell", "Small", cells)

# C: 50,000 rows of two numbers and four formulas, and one sum over them.
cells = {c + "1": c.lower() for c in "ABCDEF"} | {"G1": "sum", "H1": {"formula": "=SUM(F2:F50001)"}}
for r in range(2, 50_002):
    cells.update({
        f"A{r}": random.randrange(1, 10000), f"B{r}": random.randrange(1, 10000),
        f"C{r}": {"formula": f"=A{r}*2"}, f"D{r}": {"formula": f"=A{r}+B{r}"},
        f"E{r}": {"formula": f"=IF(C{r}>D{r},C{r},D{r})"}, f"F{r}": {"formula": f"=ROUND(E{r}/3,2)"},
    })
save("C.redcell", "Formulas", cells)
