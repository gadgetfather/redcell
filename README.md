<img src="logo/redcell.png" alt="" width="128">

# Redcell

A fast, native, open source spreadsheet for macOS, written in [Blood](https://blood-lang.org).
[redcell.gadgetfather.in](https://redcell.gadgetfather.in)

## Download

[Download Redcell for Mac](https://github.com/gadgetfather/redcell/releases/latest/download/Redcell.zip). It needs macOS 15 or later on Apple Silicon.
Unpack it and move Redcell to Applications. It is signed and checked by Apple, and it's free.

> [!NOTE]
> This is the first version. Keep a copy of files that matter to you, and [tell us](https://github.com/gadgetfather/redcell/issues) about anything that goes wrong.

## What works today

- **A calculation engine** with tabs, [410+ functions](docs/functions.md), references across tabs, dates, and errors that behave as in other spreadsheets.
- **Recalculation that runs only what changed.** Editing one of a million inputs under a `SUM` of the whole column takes milliseconds. [How it works](docs/architecture.md).
- **Row and column inserts and deletes**, with every formula following along.
- **An app window** with charts, pivot tables, filters, highlights, input rules, comments, links and printing, and with copies of unsaved work in case of a crash.
- **Files**: opens and saves Excel `.xlsx`, CSV, JSON and its own [plain-text format](docs/format.md), opens Apple Numbers, older Excel `.xls` and LibreOffice `.ods`, and writes PDF and Markdown. It tells you what a format can't hold.
- **Fast**: opens 100,000 rows in about half a second. On the same Mac, Apple Numbers takes 1.4 seconds for its own file and over nine for an Excel file, which it converts first. [How we measured](docs/benchmarks.md).
- **Made for agents too**: a [command line tool and MCP server](docs/agents.md) that read and edit spreadsheets as JSON. They come inside the app.

## Build it

You need macOS 15 or later on Apple Silicon, the Xcode Command Line Tools, and Blood 0.0.23.

```sh
curl -fsSLO https://raw.githubusercontent.com/anomalyco/blood/v0.0.23/tools/install/install.sh
sh install.sh --version 0.0.23
export PATH="$HOME/.blood/bin:$PATH"

blood pkg fetch                           # Blood packages, once
blood test                                # everything
blood build --release cli_app.main -o redcell  # the command line tool
blood run --release bench.main            # speed of the engine on this machine
```

The engine in `calc/` is pure Blood and also builds on Linux.

## Contributing

Bug reports, ideas and pull requests are welcome. Start with [CONTRIBUTING.md](CONTRIBUTING.md). If you
work with a coding agent, it will find its instructions in [AGENTS.md](AGENTS.md).

## Support

If Redcell is useful to you, you can [buy me a coffee](https://buymeacoffee.com/gadgetfather).

## License

[MIT](LICENSE)
