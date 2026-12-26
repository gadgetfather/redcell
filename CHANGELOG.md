# Changelog

Follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and [Semantic Versioning](https://semver.org).

## Unreleased

## 0.2.0 - 2026-12-26

### Added

- Indented text, from the Align menu and from Excel, LibreOffice and older Excel files.
- Rotated text keeps its angle in Excel files. The window shows it level.
- Names for cells, numbers and formulas, such as `=SUM(Costs)*Tax`, in Insert > Name and in the box beside the formula bar. Excel, LibreOffice and older Excel files keep theirs, and agents can set them.
- Tables, from Insert > Table and from Excel files, with formulas such as `=SUM(Sales[Price])` and `=[@Quantity]*[@Price]`. A table takes in the row or column typed next to it, keeps its look, and comes back in Excel files.
- Colors on sheet tabs, and sheets without gridlines, from the menus and in every file that has them.
- 36 more functions, among them `NETWORKDAYS.INTL`, `TREND`, `CELL`, and `DSUM` and the others that read a small table of tests.
- Pivot tables with several values side by side, eleven kinds of summary, dates grouped by day, week, month, quarter, year or weekday, and numbers as a share of the total, their row or their column.
- Keys that people know from Excel and Numbers: fill down and right, sum, today and the time now, whole rows and columns, number formats, going through sheets, the same in every selected cell, and more. Help > Keyboard shortcuts lists them.
- ⌥Return starts a new line in a cell.
- The first formula in a column of a table fills the column.
- `(5)` is typed as -5 and `1 1/2` as one and a half, shown as a fraction.
- `A1:C1 B1:B9` in a formula is where the ranges meet, `(A1:A3, C1:C3)` is both, and `#NULL!` says they don't touch.

### Changed

- Results follow Excel where they didn't yet: dates in early 1900, `0^0`, rounding with a negative step, numbers joined to text, comparing numbers that differ only past the 15th digit, and texts such as `"5/6/2026"` read as dates the way your Mac writes them.
- Return moves to the cell below, as in Excel and Numbers, and goes back below the column where Tab began. F2, ⌥Return or a double-click edit a cell.
- Each sheet stays selected and scrolled where it was left.
- Changing the text of a cell with several lines keeps its line breaks, and rows grow when such text is filled in or pasted.
- `RAND` and its kin pick again with every change.

## 0.1.0 - 2026-12-26

The first version.

### Added

- Calculation engine with tabs, [370+ functions](docs/functions.md), references across tabs, dates and incremental recalculation.
- Opening `.xls` files of Excel 97 to 2003.
- Opening Apple Numbers `.numbers` files. Each table becomes a tab.
- Opening LibreOffice and OpenOffice `.ods` files.
- Opening and saving `.xlsx`, CSV, TSV and Redcell's own JSON format, and saving Markdown.
- The `redcell` command and MCP server.
- PDF files, and printing on a Mac, with the paper and its direction chosen for each sheet.
- Light and dark, following the Mac.
- Unsaved work comes back after a crash.
- The window shows what another program, such as an AI agent, writes to the open file, and saving asks before it replaces that.
- The `redcell` command comes inside the Mac app.
- Redcell says so when an Excel file has tables, tab colors and other things it leaves out, and saves `.xlsm` files that Excel opens.
- Errors say what went wrong and where, in the window and to agents, and each reference in a formula gets its own color while it is edited.
- Any color for cells, text and borders, and borders that are thick, double, dashed or dotted. Files keep them.
- A Number format panel with date and time styles, fractions, scientific and accounting formats, 20 currencies, red or bracketed negatives, and formats of your own.
- Columns grow when a formatted number would not fit.
- Dates can be typed the way your country writes them, such as 26/12/2026, and keep the look you typed. CSV files with such dates are read when the day and month are plain to see, and are saved back the same.
- Saving as CSV or Markdown says when charts, comments, filters, highlights or input rules are left out.
- Charts with axis names, gridlines you can turn off, values written on them, colors of your own, a legend where you want it, 100% stacking and set axis ends. Excel and LibreOffice files keep them.
- Page setup with margins, a size in percent, headers and footers with page numbers and dates, and printing only some cells, from the File menu. Excel, LibreOffice and old Excel files bring theirs along.
- Links on cells, to web pages, mail addresses and other cells, with ⌘K. A button beside the cell shows where a link leads and opens it. Files of Excel, LibreOffice and Numbers bring theirs along.
- Find and replace on every sheet at once, with a list of the cells it finds.
- Filters with rules, such as cost over 100 or a date in this month, matching all or any, kept in Excel files.
- Sorting by several columns, from the Data menu.
- Sorting from the menu on a filtered column, and Insert and Data menus on the toolbar.
- Highlights by date, by rank, by average, by another cell and by any formula, with text colors and styles. Rules of these kinds in Excel files now work.
- Words from the same column are offered while typing.
- Functions are offered while typing a formula, with help on their arguments, and a panel lists all of them. `redcell functions` tells agents the same.
- ⌘4 or F4 pins a reference with `$`.
- Whole rows in formulas, such as `2:5`. A click on a row or column header puts it in the formula being typed.
- Arrow keys pick cells while a formula is being typed.
- Sorting, filters and pivot tables start at once in long tables that have something beside them.
- Moving cells, rows and columns by dragging. Formulas elsewhere follow cells that move, also after cut and paste.
- Selecting separate cells, rows and columns with ⌘-click.
- Zoom.
- Comments on cells, also from and to other apps' files.
- Hiding sheets.
- Opening files from the Finder and the Dock, and a list of recent files.
- A logo and app icon, drawn by the Blood program in `logo/`.
- The app: menu bar, grid, tabs, formatting with fonts, charts, highlights, input rules and pivot tables.
