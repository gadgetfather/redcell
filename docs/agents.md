# Redcell for agents

The `redcell` command reads, edits and converts spreadsheets without opening a window. `redcell convert in.xlsx out.pdf` makes pages to look at. Results are
JSON on standard output. Errors are one line on standard error, with exit code 1.

```sh
blood build --release cli_app.main -o redcell

redcell info book.xlsx                      # sheets, used ranges, errors, anything it could not read
redcell read book.xlsx                      # the first sheet, as rows of values
redcell read book.xlsx 'Costs!A1:D20' --full  # with formulas, and the text cells show
redcell find book.xlsx invoice
redcell set book.xlsx A1=5 'B1==A1*2'       # everything after the first = is what you would type
redcell edit book.xlsx edits.json --out new.xlsx
redcell convert book.xlsx book.md
redcell functions lookup                    # functions for formulas, with their arguments
```

Formats, by file ending: `.xlsx`, `.csv`, `.tsv`, `.json`, `.redcell`, `.xls`, `.ods` and Apple `.numbers` for reading, and `.md` for writing. The best one
for an agent to read, compare or write by hand is [`.redcell`](format.md), which is plain JSON and keeps everything.

When a format can't hold something, or a file had something Redcell can't read, the answer has a
`losses` list that says what. Pass it on to the person you work for.

## In the Mac app

The app has the command inside it: `/Applications/Redcell.app/Contents/Helpers/redcell`, if the app is in Applications.

The person can keep the file open in the window meanwhile. The window shows your changes about a second after you save.
If the person has changes of their own that are not saved, the window keeps those and asks before it replaces yours.
Read the file again before each round of edits, since the person may have saved something new.

## MCP server

`redcell mcp` serves the same work as tools over standard input and output: `info`, `read`, `find`,
`functions`, `edit` and `convert`.

```json
{"mcpServers": {"redcell": {"command": "/Applications/Redcell.app/Contents/Helpers/redcell", "args": ["mcp"]}}}
```

It can read and write any file your account can, so start it only for agents you trust with that.

## Edits

A JSON list, carried out in order. If one is refused, nothing is saved, and the message says which and why.
A misspelt key is refused, not ignored.

```json
[
  {"op": "set", "range": "A1", "values": [["Item", "Qty", "Price"], ["Pens", 4, 1.5]]},
  {"op": "set", "cell": "D2", "value": "=B2*C2"},
  {"op": "format", "range": "C2:D2", "format": "currency", "currency": "$"},
  {"op": "chart", "range": "A1:B2", "kind": "column", "title": "Quantities"}
]
```

Any edit also takes `sheet`, a sheet's name. Without it, or a name in the range (`Costs!A1`), the first sheet
is meant. The [functions](functions.md) are Excel's. Text goes in as if typed: `"=A1*2"` is a formula, `"$5"` money, `"2026-01-31"` a date. Add
`"raw": true` to keep text as it is.

A formula with several results, such as `=SORT(A2:A9)`, fills the cells below and beside it. Write it once, in the first cell. When reading
cells, the others have a `filledBy` with the name of that cell.

| op | needs | may have |
|---|---|---|
| `set` | `cell` or `range` with `value`; or `range` with `values` (rows); or `cells` (`{"A1": 5}`) | `raw` |
| `clear` | `range` | |
| `format` | `range` | `bold` `italic` `underline` `strike` `wrap` `size` `font` `decimals` `fill` `color` `align` `valign` `indent` `format` `currency` `border` `borderColor` `borderLine` (`thin` `medium` `thick` `double` `dashed` `dotted`) |
| `insertRows` `deleteRows` | `at` (row number) | `count` |
| `insertColumns` `deleteColumns` | `at` (letters) | `count` |
| `addSheet` | | `name` |
| `renameSheet` | `name` | |
| `copySheet` | | `name` |
| `moveSheet` | `to` (1 is first) | |
| `deleteSheet` | | |
| `hideSheet` `showSheet` | | |
| `merge` `unmerge` | `range` | |
| `fill` | `from`, `to` (contains `from`) | |
| `sort` | `range`, `by` (a column, or a list of `{"column", "descending"}`) | `header` `descending` |
| `filter` | `range` | `show` or `hide`: `{"Column": ["text"]}`; `rules`: a list of `{"column", "when"}` with what `highlight` takes; `match`: `all` or `any` |
| `clearFilter` | | |
| `replace` | `find`, `with` | `range` `everySheet` `matchCase` `wholeCell` `formulas` |
| `tabColor` | | `color`, or none to take it off |
| `gridlines` | `show`: `true` `false` | |
| `name` | `name`, and `range` or `formula` | Names cells, a number or a calculation, for formulas to use: `=SUM(Costs)` |
| `removeName` | `name` | |
| `freeze` | | `rows` `columns` |
| `comment` | `cell`, `text` (empty takes it away) | `author` |
| `link` | `cell`, `to`: a web or mail address or cells such as `Sheet2!A1`, empty to remove | `text` (what the cell says) |
| `page` | | `paper` (`A4` `Letter` `A3` `A5` `Legal` `Tabloid`) `orientation` (`portrait` `landscape`) `fitWidth` `scale` (percent) `margins` (`{"top": 72, "right": 36, "bottom": 72, "left": 36}` in points) `header` `footer` (`{"left": "", "middle": "{page} of {pages}", "right": "{date}"}`, also `{sheet}` `{file}` `{time}`) `area` (the only cells to print), for PDFs and printing. What you leave out stays |
| `size` | `row` or `column` | `to` `size` (points) `hidden` |
| `table` | `range`, `name`, `header` (false if the first row is no names), `totals` (true if the last row is totals) | Makes cells a table: formulas say `Sales[Price]`, or `[@Price]` for the same row. `renameTable` takes `name` and `to`; `removeTable` takes `name` and keeps the cells. Ranges in other edits can be `Sales[Price]` too |
| `chart` | `range`, `kind`: `column` `bar` `line` `area` `pie` `scatter` | `labels` (a range, when the names are not beside the numbers) `title` `stacked` `shares` (100%) `labelAxis` `valueAxis` (names) `min` `max` `gridlines` `values` (write each number) `legend`: `none` `top` `right` `bottom` `colors` `x` `y` `width` `height` |
| `pivot` | `range`, `rows`, `value` or `values` | `columns` `summary` `share` `name` |
| `highlight` | `range`, `when` | as in [the format](format.md#highlights) |
| `inputRule` | `range`, `accept` | as in [the format](format.md#input-rules) |
| `clearHighlights` `clearInputRules` | `range` | |

- `format` is `general`, `number`, `currency`, `percent`, `date`, `time`, `datetime`, or a code as in Excel, such as `"0.000"`.
- `border` is `none`, `all`, `outside`, `top`, `bottom`, `left` or `right`.
- `summary` is `sum`, `count`, `average`, `min` or `max`.
- In `sort`, `filter` and `pivot`, a column is its letters or the text of its header.
- `pivot` groups dates with `{"column": "Date", "by": "month"}` in `rows` or `columns`, and shows several numbers with `"values": ["Price", {"column": "Price", "share": "total"}, {"column": "Item", "summary": "unique"}]`. The words are in [the file format](format.md).
