# Redcell website

Plain HTML, CSS and JavaScript with no build step. Open `index.html`, or serve this folder with any static host.

- `index.html`, `style.css`: the page
- `sheet.js`: the small spreadsheet engine behind the live preview (separate from the Mac app)
- `site.js`: the live sheet's grid and editing
- `sheet.test.js`: engine tests, run with `node --test website/*.test.js` from the repository root

- `cells.webp`: the logo's nine cells without their tile, rendered by the program in `logo/`
- `app.webp`: Redcell's own window, from the development build

The look follows the logo: `--red`, `--cream` and a near-black red ground, with nine rounded cells for the features.

"Nine cells, already working" lists only what the development build does. The calls under "Your agent skips the window" were sent to `redcell mcp`, and the answers are what came back: run them again if the server changes. Take `app.webp` again when the window changes.

At launch:

- Point the "Download for Mac" button at the file, drop its "Coming soon", and give the closing section its own button, version and size.
- Add a GitHub link beside "Buy me a coffee", and answer "Where is the source code?" with it.
- Say how to connect an agent, with the MCP setup from `docs/agents.md` (the command is inside the app, at `Contents/Helpers/redcell`).
- Once it is seen working in the real window on a Mac, say that an open sheet shows what an agent changes, and that Save asks before replacing it.

The times under "100,000 Excel rows open in half a second" come from `docs/benchmarks.md`. Change both together, and link to it beside the numbers once the repository is public. Say "Excel file", not "spreadsheet", and claim nothing about recalculating or scrolling against Numbers. Every speed claim names the kind of file, and there is no general "times faster".
