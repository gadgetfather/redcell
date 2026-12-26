# Roadmap

## Building now

- [x] Engine: tabs, formulas, recalculation, row and column changes
- [x] App window: grid, tabs, formula bar, editing, undo, copy and paste, autofill, find and replace
- [x] Layout: resize, freeze and merge
- [x] Formatting: number, currency and date formats, fonts, colors, borders, highlights
- [x] Data: sort, filter, dropdowns and input rules, pivot tables
- [x] Charts: column, bar, line, area, pie and scatter
- [x] Files: open and save `.xlsx`, CSV and JSON, and save PDF and Markdown
- [x] Open `.xls`, `.ods` and Apple `.numbers`
- [x] Agents: a command line tool with JSON output, and an MCP server
- [ ] A signed and notarized download
- [x] A [published benchmark](benchmarks.md) against Apple Numbers, with its method
- [x] Formulas that fill several cells, such as `FILTER`, `SORT` and `UNIQUE`, and `LET`

## Up next

Everyday things that people coming from Apple Numbers would miss first, in build order.

- [x] Copies of unsaved work every few seconds, so it comes back after a crash
- [x] Opening files from the Finder and the Dock, and a list of recent files
- [x] Hiding sheets
- [ ] Comments on cells
- [ ] Zoom
- [ ] Selecting separate cells, rows and columns with ⌘-click
- [ ] Moving cells, rows and columns by dragging
- [ ] Suggestions from the same column while typing
- [ ] A list of functions with help, and one key to pin a reference
- [ ] Sorting by several columns in the window
- [ ] Filters with rules, matching all or any
- [ ] Date and time styles, and dates typed the way each country writes them
- [ ] Fractions, scientific and accounting formats, more currencies, and custom formats in the window
- [ ] Any color, and border colors, thickness and line styles
- [ ] Highlights by date, by another cell's value, and with text styles
- [ ] Chart axis names, gridlines, value labels, colors and legend
- [ ] More print settings: margins, scale, headers and footers
- [ ] Links that open
- [ ] Find in the whole document

## After that

- **Formulas:** header names such as `SUM(Revenue)`, errors that explain themselves, `LAMBDA` and its helpers, durations, `REGEX` and other text functions, bond functions
- **Pivot tables:** several values, dates grouped by month or year, sorted groups, optional totals, the rows behind a number
- **Grouped rows** with subtotals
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

- Saving `.numbers` files. Apple doesn't document the format, and a mistake could damage a file.
- Live stock prices and exchange rates. Redcell works without the internet.
- Built-in writing and image tools. [Any agent can work with Redcell](agents.md) instead.
- Video, sound, 3D objects, drawings and photo editing
- iCloud, Handoff and Box features. A document is an ordinary file, so any synced folder works.
- Numbers '09 files and package files
