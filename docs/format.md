# The `.redcell` file format

JSON in UTF-8. It holds everything a Redcell document has, and the same document always gives the same
bytes with one cell a line, so files compare well in git. The smallest document:

```json
{"format": "redcell", "sheets": [{"name": "Costs", "cells": {"A1": "Rent", "B1": 1200, "B2": {"formula": "=B1*12"}}}]}
```

At the top: `format` (always `"redcell"`), `version` (now 1; Redcell refuses newer ones),
`styles` and `sheets`. Anything left out has its usual value. Ranges are written `B2:C9`, `A:C`, `2:5`, or
with a sheet, `Costs!B2:C9`. Colors are `#rrggbb`. Sizes and places are in points.

## Cells

`cells` maps a place to a value: a number, a text, `true` or `false`. A cell with more to say is an object:

| Key | Meaning |
|---|---|
| `value` | What the cell holds. For a formula, its last result, which you can leave out: Redcell calculates it on opening |
| `formula` | The formula, with or without the `=` |
| `error` | A formula's result when it is an error, such as `#DIV/0!` |
| `style` | Which of `styles`, counted from 1 |

Dates are numbers of days, 1 January 1900 being 1 as in Excel, with a date format in their style.

## Names

`names`, beside `sheets`: `{"name": "Costs", "formula": "='Sheet 1'!$A$1:$A$9"}`, a word that formulas use for cells, a number or a calculation.
With `sheet`, only that sheet knows it.

## Tables

`tables`, beside `sheets`: `{"name": "Sales", "sheet": "Sheet 1", "range": "A1:D9", "columns": ["Item", "Qty", "Price", "Total"]}`. The columns are named as the first row says, unless `plainFirstRow` is true. Also `totals` (the last row is totals), `style` (a look by Excel's name, such as `TableStyleMedium2`), `tint` (its color), `bands`, `stripes`, `boldFirstColumn`, `boldLastColumn` and `filterButtons`.

## Styles

`bold`, `italic`, `underline`, `strike`, `wrap`, `size`, `font` (a family such as `Georgia`), `align` (`left` `center` `right`), `indent` (steps in from the side, up to 15), `rotate` (degrees, up to 90 either way) or `stacked`, `valign`
(`top` `middle` `bottom`), `format` (`number` `currency` `percent` `date` `time` `datetime`, or a code with
`"custom": true`), `decimals` (2 unless given), `currency` (`$` unless given), `fill`, `color`, `borderTop`, `borderRight`,
`borderBottom` and `borderLeft`. A border is a color, or `{"color": "#000000", "line": "thick"}` with one of `thin` `medium` `thick`
`double` `dashed` `mediumDashed` `dotted` `dashDot`.

## Sheets

`name`, `cells`, and:

- `frozenRows`, `frozenColumns`, and `rowHeight`, `columnWidth` for lines without a size of their own
- `rows`: `{"row": 3, "height": 40, "hidden": true, "style": 1}`
- `columns`: `{"column": "B", "width": 120}`, with the same extras
- `hidden`: `true` when the sheet has no tab
- `links`: each with `cell` and `to`, a web or mail address, or `#` and cells such as `#Sheet 2!A1`
- `page`: `{"paper": "A4", "orientation": "landscape", "fitWidth": true}`, for paper and PDFs. `fitWidth` keeps every column on one page. Also `scale` (percent, 10 to 400), `margins` (`top`, `right`, `bottom`, `left` in points, 72 to an inch), `header` and `footer` (`left`, `middle`, `right`, or one text for the middle, where `{page}`, `{pages}`, `{sheet}`, `{file}`, `{date}` and `{time}` are filled in), and `area`, the only cells to print. Without `footer`, pages show the sheet name and page number
- `color`: the color of its tab, such as `#c0504d`
- `gridlines`: `false` when the window leaves out the lines between cells
- `zoom`: how large the window shows the sheet, in percent. 100 if left out
- `comments`: `{"cell": "B2", "author": "Ann", "text": "Is this right?\nBob: yes"}`, with replies on lines of their own
- `merged`: a list of ranges
- `filter`: `{"area": "A1:C9", "hidden": {"B": ["Paper"]}}`, the texts a filter hides in each column. `"rules": [{"column": "C", "when": "greater", "value": 3}]` keeps the rows that match every rule, or any of them with `"match": "any"`. The conditions are the ones highlights have
- `charts`: `kind`, `title`, `x`, `y`, `width`, `height`, `stacked`, `labels` (a range), and `series`, each with `values` and `nameFrom` (ranges) or `name`. Also `shares` (true for 100%), `labelAxis` and `valueAxis` (names), `min`, `max`, `gridlines` (true unless said), `values` (true writes each number), `legend` (`none`, `top`, `right` or `bottom`), and `colors` (one `#rrggbb` for each series, or each slice of a pie; `null` keeps the usual one)
- `pivot`: `source` (a range with a header row), `rows` and `columns` (letters, or `{"column": "A", "by": "month"}` to group dates by `day` `week` `month` `quarter` `year` `weekday`), and `value` (letters) with `summary`, or `values`: a list of `{"column": "C", "summary": "sum", "share": "total"}`. A summary is one of `sum` `count` (filled cells) `numbers` `unique` `average` `median` `min` `max` `product` `deviation` `variance`, and a share is of the `total`, `row` or `column`

### Highlights

`highlights` color cells by what they hold: `area`, `when`, and the look: `fill`, `color`, `bold`, `italic`, `underline`, `strike`.

| `when` | With |
|---|---|
| `greater` `less` `atLeast` `atMost` | `value` |
| `between` | `value`, `to` |
| `equal` `notEqual` `contains` `notContains` `startsWith` `endsWith` | `text` |
| `blank` `notBlank` `duplicate` `unique` `aboveAverage` `belowAverage` | |
| `top` `bottom` | `count`, and `percent` if that is a share of the numbers |
| `during` | `period`: `today`, `yesterday`, `tomorrow`, `last7Days`, or `this`, `last` or `next` with `Week`, `Month` or `Year`, such as `lastMonth`. Weeks start on Sunday |
| `formula` | `formula`: true for the cells to color. It is written for the first cell of `area`, and its references move along |
| `scale` | `low`, `high`: the colors of the lowest and highest number |

### Input rules

`inputRules` limit what a cell takes: `area`, `accept`, and `message` to show when something is refused.

| `accept` | With |
|---|---|
| `list` | `items`: the texts to choose from |
| `listFrom` | `from`: a range that holds them |
| `number` `whole` | `min`, `max` |
| `date` `checkbox` | |

## Other JSON

A `.json` file without `"format": "redcell"` opens as a table: a list of objects becomes a row each, with
the keys as headers.
