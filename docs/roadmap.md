# Roadmap

## Built

- [x] Engine: tabs, formulas, recalculation, row and column changes
- [x] App window: grid, tabs, formula bar, editing, undo, copy and paste, autofill, find and replace
- [x] Layout: resize, freeze and merge
- [x] Formatting: number, currency and date formats, fonts, colors, borders, highlights
- [x] Data: sort, filter, dropdowns and input rules, pivot tables
- [x] Charts: column, bar, line, area, pie and scatter
- [x] Files: open and save `.xlsx`, CSV and JSON, and save PDF and Markdown
- [x] Open `.xls`, `.ods` and Apple `.numbers`
- [x] Agents: a command line tool with JSON output, and an MCP server
- [x] A signed and notarized download
- [x] A [published benchmark](benchmarks.md) against Apple Numbers, with its method
- [x] Formulas that fill several cells, such as `FILTER`, `SORT` and `UNIQUE`, and `LET`

## Before the first release

Found by checking Redcell against what people dislike about other spreadsheets.

- [x] Quick sorting, filters and pivot tables in long tables that have something beside them
- [x] Arrow keys that pick cells while typing a formula
- [x] Saying so when an Excel file has something Redcell drops: page breaks, tables, raised text, double underlines and shrunk text
- [x] `.xlsm` files that Excel still opens after a save
- [x] Errors that explain themselves, and every reference in a formula shown in its own color
- [x] Sorting from the filter menu, and charts, pivot tables and highlights within reach of the toolbar

## Everyday features

Everyday things that people coming from Apple Numbers would miss first, in build order.

- [x] Copies of unsaved work every few seconds, so it comes back after a crash
- [x] Opening files from the Finder and the Dock, and a list of recent files
- [x] Hiding sheets
- [x] Comments on cells
- [x] Zoom
- [x] Selecting separate cells, rows and columns with ⌘-click
- [x] Moving cells, rows and columns by dragging
- [x] Suggestions from the same column while typing
- [x] A list of functions with help, and one key to pin a reference
- [x] Sorting by several columns in the window
- [x] Filters with rules, matching all or any
- [x] Date and time styles, and dates typed the way each country writes them
- [x] Fractions, scientific and accounting formats, more currencies, and custom formats in the window
- [x] Any color, and border colors, thickness and line styles
- [x] Highlights by date, by another cell's value, and with text styles
- [x] Chart axis names, gridlines, value labels, colors and legend
- [x] More print settings: margins, scale, headers and footers
- [x] Links that open
- [x] Find in the whole document
- [x] Pivot tables with several values, eleven kinds of summary, dates by week, month, quarter or year, and shares of a total

## After that

- **Formulas:** header names such as `SUM(Revenue)` without a table, `LAMBDA` and its helpers, complex numbers, `GETPIVOTDATA`, durations, `REGEX` and other text functions, bond functions, `LINEST` and forecasts with seasons
- **Pivot tables:** groups sorted by their numbers, optional totals, filters, numbers in ranges, the rows behind a number, and Excel's own pivot tables in Excel files
- **Grouped rows** with subtotals
- **Excel looks:** three-color scales, data bars, icon sets, highlights by formula, and drawing rotated text at its angle (files keep the angle already)
- **Charts:** donut, radar, bubble and mixed charts, a second axis, trendlines, error bars, reference lines, cells that aren't side by side
- **Pictures, text boxes, shapes and lines**
- **Cells:** several looks in one cell's text, star ratings, sliders and steppers
- **Files:** several documents open at once, earlier versions, templates, import settings, CSV of every sheet
- **Editing:** swapping rows and columns, inserting copied rows, lowest and highest of a selection, spelling
- **Sheets:** table styles, colored tabs, locking
- **VoiceOver** in the grid

## Later

- Live collaboration
- Macros, Shortcuts and AppleScript
- Password-protected files, once there is audited encryption to build on
- Several separate tables on one sheet
- Right-to-left and vertical text, and Arabic, Hebrew, Hindi and other joined scripts in PDFs
- The app in other languages
- Arranging objects: layers, groups, guides and shadows
- Text layout: lists, columns, tab stops, paragraph styles, raised and lowered text
- Pictures behind cells, sheet backgrounds, captions and equations
- 3D and interactive charts
- iPhone and iPad

## Not planned

- Windows and Linux, for now
- Saving `.numbers` files. Apple doesn't document the format, and a mistake could damage a file.
- Live stock prices and exchange rates. Redcell works without the internet.
- Built-in writing and image tools. [Any agent can work with Redcell](agents.md) instead.
- Video, sound, 3D objects, drawings and photo editing
- iCloud, Handoff and Box features. A document is an ordinary file, so any synced folder works.
- Numbers '09 files and package files
