# How Redcell works

Redcell is a Blood workspace. Each folder is a package, and dependencies point one way: everything
uses `calc`, and `calc` uses nothing from the host.

| Package | What it does | Can touch |
|---|---|---|
| `calc` | Cells, formulas, recalculation, and the document around them: styles, undo, filters, charts | Nothing: no files, clock or window |
| `files` | Turns file bytes into a document and back, and carries out JSON edits | Nothing |
| `cli` | The `redcell` command and MCP server | Files, standard input and output |
| `mac` | The menu bar at the top of the Mac's screen and the print window, the one part in Objective-C | macOS |
| `app` | The window over a `calc.Doc`. `disk.blood` holds everything that opens or saves files | Window, files, clipboard |
| `bench` | Times `calc` on large books | Standard output |

`calc` declares `caps: []`, so the compiler refuses host access in it. That keeps the engine easy to
test and safe to run on files from strangers.

## A formula's life

1. **Typed text becomes content.** `parse_input` (`calc/format.blood`) decides whether `$5`, `12%`,
   `2026-12-26` or `=A1*2` is a number, a date or a formula.
2. **A formula becomes a small program.** `compile` (`calc/parse.blood`) turns `=A1*2+1` into the steps
   `A1`, `2`, `*`, `1`, `+`. Running a flat list of steps is faster than walking a tree.
3. **Its inputs are recorded** in the dependency index, described below.
4. **It runs** in `eval` (`calc/eval.blood`). The function library is there, in `calc/more.blood` and in `calc/extra.blood`.
   `OFFSET` and `INDIRECT` (`calc/reach.blood`) only know which cells they read once they have run. The
   book notes those cells in the index, and runs the formula again if they are not the ones it noted before.

## Storage

A cell takes 24 bytes. Each column is split into blocks of 1,024 rows, and a block exists only if
something is in it. Neighbors in a column are neighbors in memory, so adding up a column is a straight
walk that the processor does well.

All tabs share one grid: tab 2's column A is simply a column further along. A reference to another tab
is therefore an ordinary reference, and nothing in recalculation needs to know about tabs.

## Knowing what to recalculate

When a cell changes, Redcell must find every formula that reads it, including those that read it
through a range. Listing each cell of `SUM(A1:A1000000)` would take a million entries. Instead, each
range is split into aligned blocks of 1, 2, 4, 8... rows, and the formula is listed once per block. Any
range fits in about 40 blocks. To find the readers of a cell, look up the one block of each size
that holds it.

`Book.recalc` then:

1. walks from the changed cells to everything downstream, counting how many changed inputs each formula waits for;
2. runs each formula when its last input is ready, so each one runs once and in the right order;
3. skips a formula whose inputs all turned out to have the same value as before;
4. marks formulas that depend on themselves with `#CYCLE!`, and lets the formulas after them run.

### Formulas that fill several cells

`=SORT(A2:A9)` has eight results. The first goes in its own cell and the rest are *spilled* into the empty cells below it. Such a cell
holds a value and a mark, but no formula, so files save only the first one. When the number of results changes, whatever read those cells
is recalculated in another round, until nothing changes any more.

A step of a formula can only hand on a value or an area of cells. A table that is nowhere on a sheet, such as the result of
`FILTER(...)` inside a `SORT(...)`, is therefore written on *paper*: a hidden tab after the last one, wiped after each formula.
See `calc/spread.blood`.

## Opening other apps' files

Every file, whoever made it, becomes the same `Doc` (`calc/doc.blood`): cells, styles, sizes, rules and
charts. A reader's only job is to translate. The grid, the command line and the agent server never know
where a document came from.

| File | What is inside | Reader |
| --- | --- | --- |
| `.xlsx` | A zip of XML pages | `files/xlsx_read.blood` |
| `.ods` | A zip with one large XML page | `files/ods.blood` |
| `.xls` | A small disk image full of numbered binary records | `files/xls.blood` |
| `.numbers` | A zip of compressed messages that point at each other by number | `files/numbers.blood` |

Three rules hold for all of them:

- **Nothing disappears quietly.** What a reader can't translate goes on `Doc.losses`, which the app shows
  after opening. A formula it can't translate keeps the value the other app calculated.
- **A damaged file is an error, not a crash.** Readers check every length and position they are given.
  Tests change bytes all over a file and open it again.
- **Not every format is described.** Apple doesn't describe `.numbers`, so that reader follows what the
  files themselves show, and Redcell doesn't write them.

## How it is tested

Next to the ordinary tests, `calc/verify_tests.blood` checks properties on thousands of random books:

- editing step by step gives the same result as calculating the whole book from nothing;
- changing many cells at once equals changing them one at a time;
- inserting and then deleting the same rows changes nothing;
- any typed text is accepted, and no formula text can crash the engine.

A failure is shrunk to a small example and prints a token that replays it. These tests have already
earned their keep: they found that a formula reading a cycle could show different results depending on
the order of edits.
