"""Prints every value and the median of each measure: medians.py RESULTS"""
import re
import statistics
import sys

values = {}
for line in open(sys.argv[1]):
    m = re.match(r"(\w+)\.app (?:(\S+?)#\d+|(memory)) (.*)", line)
    if m:
        for key, value in re.findall(r"(\w+)=(-?[\d.]+)", m[4]):
            values.setdefault((m[2] or m[3], key, m[1]), []).append(float(value))
for (what, key, app), all_of_them in sorted(values.items()):
    print(what, key, app, *all_of_them, "median", statistics.median(all_of_them), sep="\t")
