# Redcell website

Plain HTML, CSS and JavaScript with no build step. Open `index.html`, or serve this folder with any static host.

- `index.html`, `style.css`: the page
- `sheet.js`: the small spreadsheet engine behind the live preview (separate from the Mac app)
- `site.js`: the live sheet's grid and editing
- `sheet.test.js`: engine tests, run with `node --test website/*.test.js` from the repository root

- `cells.webp`: the logo's nine cells without their tile, rendered by the program in `logo/`
- `app.webp`: Redcell's own window, from the development build

The look follows the logo: `--red`, `--cream` and a near-black red ground, with nine rounded cells for the features.

"Nine cells, already working" lists only what the development build does. When there is a download or public code, update the opening paragraph, the note under the nine cells and the answers under Questions. Take `app.webp` again when the window changes.

The times under "A big Excel file opens in half a second" come from `docs/benchmarks.md`. Change both together, and link to it beside the numbers once the repository is public. Say "Excel file", not "spreadsheet", and claim nothing about recalculating or scrolling against Numbers.
