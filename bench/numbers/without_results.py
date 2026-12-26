"""Copies an Excel file without the results of its formulas, so that every app has to calculate them: without_results.py FROM TO"""
import re
import sys
import zipfile

with zipfile.ZipFile(sys.argv[1]) as old, zipfile.ZipFile(sys.argv[2], "w", zipfile.ZIP_DEFLATED) as new:
    for name in old.namelist():
        data = old.read(name)
        if name.startswith("xl/worksheets/"):
            data = re.sub(rb"</f><v>[^<]*</v>", b"</f>", data)
        new.writestr(name, data)
