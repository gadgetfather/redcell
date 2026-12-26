# Working on Redcell

A spreadsheet for macOS in Blood 0.0.23. Blood is new and changes often: trust the compiler and
`blood guide <topic>` over memory. Read `docs/architecture.md` before changing `calc`.

## Commands

```sh
blood check              # types and ownership; the errors usually name the fix
blood test calc          # engine tests, seconds
blood test calc -k TEXT  # tests whose name contains TEXT
blood test               # everything
blood lint
blood run --release bench.main
```

On Linux, `calc` needs only Clang. Building `app` there needs Clang 19 and the packages in Blood's `pkg/ui/README.md`.

## Layout

- `calc/`: the engine. Pure (`caps: []`). `book.blood` storage and recalculation, `parse.blood` formulas to steps, `eval.blood`, `more.blood`, `extra.blood`, `reach.blood` and `standard.blood` functions (list them in `docs/functions.md`), `refs.blood` references, `format.blood` text to values and back.
- `files/`: every file format, from bytes to `calc.Doc` and back, and `edits.blood`, the JSON edits agents make. Pure too. `docs/format.md` and `docs/agents.md` describe them: keep them true.
- `cli/`: the `redcell` command and its MCP server.
- `mac/`: the menu bar and the print window, in Objective-C, because Blood's `ui` has neither. `mac.h` describes them.
- `app/`: the window. `view.blood` lays it out, `state.blood` and `commands.blood` change it, `paint.blood` draws cells, `bar.blood` lists the menu bar. To see a change without a screen: `redcell --headless-render out.png --size 735x700 --show Highlight [--dark] examples/orders.redcell`. `bench/`: timings.
- `logo/`: draws the logo. After changing it, run `blood run --release logo.main -- logo/Redcell.icns` and `blood run --release logo.main -- logo/redcell.png 512`. `website/`: the site.

## Rules

- `calc` never does I/O. The time comes in through `Book.now`.
- After `Book.put`, call `recalc` with every place you changed. `set` does both for one cell.
- A column in a `Pos` counts across tabs. Build one with `Pos.on(tab, row, col)`, and use `local_col` for the letter.
- Text from a file or a person must never trap. Check sizes before arithmetic; Blood traps on overflow.
- Never drop something from an opened file silently. Keep it, or tell the person.
- Do not use Blood's cryptography or TLS, directly or through a package: both are unaudited. Redcell works on local files and needs no network.
- A new thing in a document goes in `sample()` in `files/sample_tests.blood`, so every format is checked for keeping it.
- A change to recalculation or references needs a property in `calc/verify_tests.blood`, not only examples.
- When a property fails, replay it with the token it prints before changing code.

## Blood traps we hit

- `$` in a string interpolates. Write `$$`, or a raw string `r"$A$1"`.
- A slice such as `s[1..]` borrows. Write `s[1..].clone()` to keep it.
- `test` is a keyword.
