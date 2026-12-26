# Redcell website

Plain HTML, CSS and JavaScript with no build step. Open `index.html`, or serve this folder with any static host.

- `index.html`, `style.css`: the page
- `sheet.js`: the small spreadsheet engine behind the live preview (separate from the Mac app)
- `site.js`: the live sheet's grid and editing
- `sheet.test.js`: engine tests, run with `node --test website/*.test.js` from the repository root

- `cells.webp`: the logo's nine cells without their tile, rendered by the program in `logo/`
- `app.webp`: Redcell's own window, from the development build

The look follows the logo: `--red`, `--cream` and a near-black red ground, with nine rounded cells for the features.

"What it does today" lists only what the development build does. The calls under "Your agent can use it too" were sent to `redcell mcp`, and the answers are what came back: run them again if the server changes. Take `app.webp` again when the window changes.

Pushing to `main` puts the site online through `.github/workflows/website.yml`. With a new version of the app, update the number and size under "Download Redcell" and the caption of the picture.

The times under "100,000 Excel rows open in half a second" come from `docs/benchmarks.md`. Change both together. Keep the Numbers files first, because they are the fairest comparison, and claim nothing about memory. Say "Excel file", not "spreadsheet", and claim nothing about recalculating or scrolling against Numbers. Every speed claim names the kind of file, and there is no general "times faster".

The words follow Akshay's writing style: short, plain sentences with one fact each, contractions, no hype, straight quotes.
